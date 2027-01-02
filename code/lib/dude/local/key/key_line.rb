require_relative 'section'
require_relative '../section/items'
require_relative '../../refusal'

module Dude
  module Local
    module Key
      class KeyLine
        Items = Local::Section::Items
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
          return replaced.join if target

          inserted.join
        end

        def row
          at = target
          part = span(at)
          Items.new(@lines[part]).numbered[at - part.first].chomp
        end

        private

        def unended? = @lines.any? && !@lines.last.end_with?("\n")

        def span(at)
          heads = Section.headings(@lines, DEPTH)
          top = heads.select { _1 < at }.max
          (top ? top + 1 : 0)...(heads.find { _1 > at } || @lines.size)
        end

        def home = @key == 'riley' ? RILEY : TODO

        def target
          found = @lines.each_index.select { |at| @lines[at].match?(@prefix) }
          body = Section.new(@lines, home, LEVEL, DEPTH).body
          found.find { |at| body.cover?(at) } || fallback(found)
        end

        def fallback(found)
          return found.first unless home == RILEY

          todo = Section.new(@lines, TODO, LEVEL, DEPTH).body
          found.find { |at| !todo.cover?(at) }
        end

        def cut
          at = target
          raise Refusal, "No line for #{@key} to cut" unless at

          @lines.reject.with_index { |_, index| index == at }.join
        end

        def entry = "- #{@key}: #{@words}\n"

        def replaced
          at = target
          @lines.dup.tap { |lines| lines[at] = entry }
        end

        def inserted
          section = Section.new(@lines, home, LEVEL, DEPTH)
          return filled(section) if section.start
          return riley_placed if home == RILEY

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
