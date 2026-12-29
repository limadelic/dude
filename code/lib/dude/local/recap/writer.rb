require_relative '../key/section'
require_relative 'disk'

module Dude
  module Local
    module Recap
      class Writer
        Section = Key::Section

        HEADING = 'New'
        LEVEL = '##'

        def initialize(merge, block, disk: Disk.new)
          @merge = merge
          @block = block
          @disk = disk
        end

        def call
          rows = @merge.rows
          return false if rows.empty? || !@block.writable?

          save(rows.map(&:b))
        end

        private

        def save(rows)
          path = @disk.target(@block.path)
          @disk.replace(path, merged(@disk.read(path), rows).join)
          true
        rescue SystemCallError
          false
        end

        def merged(text, rows)
          lines = terminated(text.lines)
          section = Section.new(lines, HEADING, LEVEL)
          return appended(lines, rows) unless section.start

          lines.insert(section_end(lines, section), *rows)
        end

        def section_end(lines, section)
          at = section.stop
          at -= 1 while at > section.start + 1 && lines[at - 1].strip.empty?
          at
        end

        def appended(lines, rows)
          gap = lines.empty? ? [] : ["\n"]
          [*lines, *gap, "## #{HEADING}\n", "\n", *rows]
        end

        def terminated(lines)
          return lines if lines.empty? || lines.last.end_with?("\n")

          [*lines[0...-1], "#{lines.last}\n"]
        end
      end
    end
  end
end
