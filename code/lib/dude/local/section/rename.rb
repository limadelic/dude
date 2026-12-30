require_relative '../../files'
require_relative '../../dudes/parentage'
require_relative '../key/section'
require_relative 'index'

module Dude
  module Local
    module Section
      class Rename
        Section = Key::Section
        HEADING = Index::HEADING
        ROW = Index::ROW
        MARK = Dudes::Parentage::MARK

        def initialize(home, target, names)
          @home = home
          @target = target
          @names = names
        end

        def call = edit_local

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
          @names.to_h { |old, new| [last_fork(old), last_fork(new)] }
        end

        def last_fork(name)
          name.split(MARK).last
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
