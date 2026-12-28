require_relative 'section'
require_relative '../../refusal'

module Dude
  module Local
    module Key
      class KeyLine
        TODO = 'Todo'
        LEVEL = '##'
        DEPTH = '#{1,2}'

        def initialize(text, key, words)
          @lines = text.lines
          @lines[-1] = "#{@lines[-1]}\n" if unended?
          @key = key
          @words = words
          @prefix = /\A- #{Regexp.escape(key)}: /
        end

        def call
          return cut unless @words
          return replaced.join if @lines.any? { |line| line.match?(@prefix) }

          inserted.join
        end

        private

        def unended? = @lines.any? && !@lines.last.end_with?("\n")

        def cut
          raise Dude::Refusal, "No line for #{@key} to cut" unless found?

          @lines.reject { |line| line.match?(@prefix) }.join
        end

        def found? = @lines.any? { |line| line.match?(@prefix) }

        def entry = "- #{@key}: #{@words}\n"

        def replaced
          @lines.map { |line| line.match?(@prefix) ? entry : line }
        end

        def inserted
          section = Section.new(@lines, TODO, LEVEL, DEPTH)
          return [*@lines, "\n", "## #{TODO}\n", entry] unless section.start

          filled = section.body.reject { |i| @lines[i].strip.empty? }.last
          @lines.dup.insert(filled ? filled + 1 : section.start + 1, entry)
        end
      end
    end
  end
end
