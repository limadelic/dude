require_relative 'section'
require_relative '../../refusal'

module Dude
  module Local
    module Key
      class KeyLine
        TODO = 'Todo'
        RILEY = 'Riley'
        LOCALS = 'Locals'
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
          raise Refusal, "No line for #{@key} to cut" unless found?

          @lines.reject { |line| line.match?(@prefix) }.join
        end

        def found? = @lines.any? { |line| line.match?(@prefix) }

        def entry = "- #{@key}: #{@words}\n"

        def replaced
          @lines.map { |line| line.match?(@prefix) ? entry : line }
        end

        def inserted
          name = @key == 'riley' ? RILEY : TODO
          section = Section.new(@lines, name, LEVEL, DEPTH)
          return filled(section) if section.start
          return riley_placed if name == RILEY

          [*@lines, "\n", "## #{TODO}\n", entry]
        end

        def filled(section)
          last = section.body.reject { |i| @lines[i].strip.empty? }.last
          @lines.dup.insert(last ? last + 1 : section.start + 1, entry)
        end

        def riley_placed
          at = @lines.index { |line| section?(line) }
          return [*@lines, "\n", "## #{RILEY}\n", entry] unless at

          [*@lines[0...at], "## #{RILEY}\n", entry, "\n", *@lines[at..]]
        end

        def section?(line)
          Section.heading?(line, LEVEL) && line.rstrip != "#{LEVEL} #{LOCALS}"
        end
      end
    end
  end
end
