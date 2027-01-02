require_relative '../../../files'
require_relative 'order'
require_relative 'saying'

module Dude
  module Dudes
    module Talk
      module Loops
        class Human
          LOOP = Saying::LOOP
          USER = '"user"'.freeze
          ATTACHMENT = '"attachment"'.freeze

          def initialize(path)
            @path = path
          end

          def last
            return unless @path && Files.file?(@path)

            lines = Files.foreach(@path)
            lines.each_with_object({}) { |line, found| add(found, line) }
          end

          private

          def add(found, line)
            row = row(line)
            remember(found, row) if row
          end

          def remember(found, row)
            saying = Saying.new(row)
            return queued(found, saying) if saying.attachment?
            return peer(found, saying.words) if saying.peer?

            record(found, saying.body) if saying.counted?
          end

          def queued(found, saying)
            queue = saying.queued
            return unless queue
            return peer(found, queue.prompt) unless queue.human?

            record(found, queue.prompt)
          end

          def peer(found, text)
            return unless Order.sent?(text)

            found[:peer] = [found[:peer], text].compact.join("\n")
          end

          def record(found, text)
            return if text.to_s.strip.empty?

            found.delete(:last_loop)
            found[:last] = text
            loop_order(found, text)
          end

          def loop_order(found, text)
            return unless Saying.command(text) == LOOP

            args = Saying.args(text)
            found[:loop] = args
            found[:last_loop] = args
          end

          def row(line)
            return unless line.include?(USER) || line.include?(ATTACHMENT)

            data = Files.data(line.dup.force_encoding('UTF-8').scrub)
            data if data.is_a?(Hash)
          end
        end
      end
    end
  end
end
