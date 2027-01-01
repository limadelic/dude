require_relative '../../files'
require_relative '../key/section'
require_relative 'index'
require_relative 'moved_fork'

module Dude
  module Local
    module Section
      class Rename
        Section = Key::Section
        HEADING = Index::HEADING
        ROW = Index::ROW

        def initialize(home, target, names)
          @home = home
          @target = target
          @names = names
        end

        def call
          edit_local
          @names.each { |old, new| MovedFork.new(@home, old, new).call }
        end

        private

        def edit_local
          path = File.join(@home, 'CLAUDE.local.md')
          return unless Files.exist?(path)

          Files.write(path, rename_rows(read(path)))
        end

        def rename_rows(text)
          lines = text.lines
          section = Section.new(lines, HEADING)
          section.body.each { |i| lines[i] = rename_row(lines[i]) }
          lines.join
        end

        def rename_row(line)
          line.sub(ROW) do
            name, path = $1, $2
            next $& unless Index.local?(path)

            "- #{row_name(name)}: #{row_path(path)}"
          end
        end

        def row_name(name)
          @names.fetch(name) { short_names.fetch(name, name) }
        end

        def short_names
          @names.to_h do |old, new|
            [MovedFork.last_fork(old), MovedFork.last_fork(new)]
          end
        end

        def row_path(path)
          return path unless @target && Files.identical?(
            File.dirname(path),
            @home
          )

          File.join(@target, File.basename(path))
        end

        def read(path) = Files.read(path, encoding: 'UTF-8')
      end
    end
  end
end
