require_relative '../../../files'
require_relative '../../../local/key/section'
require_relative '../../../local/locals/index'
require_relative '../../parentage'
require_relative '../../homes'

module Dude
  module Dudes
    module Moves
      module Relocate
        class Rename
          include Local
          Section = Local::Key::Section
          Index = Local::Locals::Index
          HEADING = Index::HEADING
          ROW = Index::ROW
          MARK = Parentage::MARK

          FRONTMATTER = /\A---\n.*?\n---\n/m
          NAME_LINE = /^name: .*$/

          def initialize(home, names, shared = false)
            @home = home
            @names = names
            @shared = shared
          end

          def homes
            @homes ||= moves? && moved? ? { @home => folder_path } : {}
          end

          def agents
            @agents ||= moves? ? agent_names : {}
          end

          def call
            agents.each { |old, new| rename_agent(old, new) }
            edit_local
            homes.each { |from, to| Files.mv(from, to) }
          end

          private

          def old_name
            @names.keys.first
          end

          def new_name
            @names.values.first
          end

          def last_part(name)
            name.split('.').last
          end

          def old_names
            [old_name, last_part(old_name)]
          end

          def new_for(name)
            name == old_name ? new_name : last_part(new_name)
          end

          def moves?
            !@shared && Homes.home?(@home) &&
              old_names.include?(File.basename(@home))
          end

          def moved? = folder_path != @home

          def folder_path
            File.join(File.dirname(@home), new_for(File.basename(@home)))
          end

          def agent_path(name)
            File.join(@home, '.claude', 'agents', "#{name}.md")
          end

          def agent_names
            names = old_names.select { |name| Files.exist?(agent_path(name)) }
            names.to_h { |name| [name, new_for(name)] }
          end

          def rename_agent(old, new)
            path = agent_path(new)
            Files.rename(agent_path(old), path)
            Files.write(path, rename_front(read(path), new))
          end

          def rename_front(text, name)
            text.sub(FRONTMATTER) do |front|
              front.sub(NAME_LINE, "name: #{name}")
            end
          end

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
            return path unless moves? && Files.identical?(
              File.dirname(path),
              @home
            )

            File.join(folder_path, File.basename(path))
          end

          def read(path) = Files.read(path, encoding: 'UTF-8')
        end
      end
    end
  end
end
