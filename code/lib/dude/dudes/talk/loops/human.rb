require_relative '../../../files'
require_relative '../order'
require_relative 'stop'

module Dude
  module Dudes
    module Talk
      module Loops
        class Human
          USER = '"user"'.freeze
          ATTACHMENT = '"attachment"'.freeze
          LOOP = '/loop'.freeze
          MESSAGE = %r{<command-message>.*?</command-message>\s*}m
          COMMAND = %r{\A\s*(?:#{MESSAGE})?<command-name>(.*?)</command-name>}m
          ARGS = %r{<command-args>(.*?)</command-args>}m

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
            return queued(found, row) if row['type'] == 'attachment'
            return peer(found, text(content(row))) if peer?(row)

            message = classify(body(row)) if counted?(row)
            record(found, message) if message
          end

          def peer(found, text)
            return unless Order.from_shell?(text)

            found[:peer] = [found[:peer], text].compact.join("\n")
          end

          def record(found, message)
            found.delete(:peer)
            found.delete(:loop) if stop?(message)
            found[:last] = message
            found[message.first] = message.last
          end

          def queued(found, row)
            att = row['attachment']
            return unless att.is_a?(Hash) && att['type'] == 'queued_command'
            return peer(found, text(att['prompt'])) unless kind(att) == 'human'

            message = classify(text(att['prompt']))
            record(found, message) if message
          end

          def row(line)
            return unless line.include?(USER) || line.include?(ATTACHMENT)

            data = Files.data(line.dup.force_encoding('UTF-8').scrub)
            data if data.is_a?(Hash)
          end

          def peer?(row) = kind(row) == 'peer'

          def stop?(message)
            message.first == :plain && Stop.order?(message.last)
          end

          def counted?(row)
            row['type'] == 'user' && !row['isMeta'] &&
              !row['isSidechain'] && !row['isCompactSummary'] &&
              row['promptSource'] != 'system'
          end

          def body(row)
            content = content(row)
            return text(content) if kind(row) == 'human'
            return content if row['origin'].nil? && command?(content)
          end

          def kind(row)
            origin = row['origin']
            origin['kind'] if origin.is_a?(Hash)
          end

          def command?(content)
            content.is_a?(String) && COMMAND.match?(content)
          end

          def content(row)
            message = row['message']
            message['content'] if message.is_a?(Hash)
          end

          def text(content)
            return content if content.is_a?(String)
            return '' unless content.is_a?(Array)

            parts = content.select { |part| text_part?(part) }
            parts.map { _1['text'] }.join("\n")
          end

          def text_part?(part)
            return false unless part.is_a?(Hash)

            part['type'] == 'text' && part['text'].is_a?(String)
          end

          def classify(body)
            return if body.to_s.strip.empty?

            command = COMMAND.match(body)
            return [:plain, body.strip] unless command
            return [:command, body] unless command[1] == LOOP

            [:loop, body[ARGS, 1].to_s.strip]
          end
        end
      end
    end
  end
end
