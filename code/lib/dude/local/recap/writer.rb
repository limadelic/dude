require 'tempfile'
require_relative '../section'

module Dude
  module Local
    module Recap
      class Writer
        HEADING = 'New'
        LEVEL = '##'
        MODE = 0o644

        def initialize(merge, block)
          @merge = merge
          @block = block
        end

        def call
          rows = @merge.rows
          return false if rows.empty? || !@block.writable?

          save(rows.map(&:b))
        end

        private

        def save(rows)
          path = target
          replace(path, merged(current(path), rows).join)
          true
        rescue SystemCallError
          false
        end

        def current(path)
          File.exist?(path) ? File.binread(path) : ''.b
        end

        def target
          path = @block.path
          File.exist?(path) ? File.realpath(path) : path
        end

        def replace(path, text)
          Tempfile.create(['.local', '.tmp'], File.dirname(path)) do |file|
            stage(file, text, mode_of(path))
            File.rename(file.path, path)
          end
        end

        def stage(file, text, mode)
          file.chmod(mode)
          file.binmode
          file.write(text)
          file.close
        end

        def mode_of(path)
          File.exist?(path) ? File.stat(path).mode & 0o7777 : MODE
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
