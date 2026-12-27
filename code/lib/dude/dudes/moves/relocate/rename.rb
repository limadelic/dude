require 'fileutils'
require_relative '../../../local/index'
require_relative '../../../local/section'
require_relative '../../parentage'
require_relative '../../../homes'

module Dude
  module Dudes
    module Moves
      module Relocate
        class Rename
          FRONTMATTER = /\A---\n.*?\n---\n/m
          NAME_LINE = /^name: .*$/

          def initialize(home, names, shared = false, files = File,
            mover = FileUtils)
            @home = home
            @names = names
            @shared = shared
            @files = files
            @mover = mover
          end

          def homes
            @homes ||= moves? && moved? ? { @home => folder_path } : {}
          end

          def agents
            @agents ||= moves? ? agent_names : {}
          end

          def call
            agents.each { |old, new| rename_agent(old, new) }
            rename_locals
            homes.each { |from, to| @mover.mv(from, to) }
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
            [old_name, last_part(old_name)].uniq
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
            names = old_names.select { |name| @files.exist?(agent_path(name)) }
            names.to_h { |name| [name, new_for(name)] }
          end

          def rename_agent(old, new)
            path = agent_path(new)
            @files.rename(agent_path(old), path)
            @files.write(path, rename_frontmatter(read(path), new))
          end

          def rename_frontmatter(text, name)
            text.sub(FRONTMATTER) do |front|
              front.sub(NAME_LINE, "name: #{name}")
            end
          end

          def rename_locals
            path = File.join(@home, 'CLAUDE.local.md')
            return unless @files.exist?(path)

            @files.write(path, rename_rows(read(path)))
          end

          def rename_rows(text)
            lines = text.lines
            Local::Section.new(lines, Local::Index::HEADING).body.each do |index|
              lines[index] = rename_row(lines[index])
            end
            lines.join
          end

          def rename_row(line)
            line.sub(Local::Index::ROW) do
              name, path = $1, $2
              next $& unless Local::Index.local?(path)

              "- #{row_name(name)}: #{row_path(path)}"
            end
          end

          def row_name(name)
            @names.fetch(name) { short_names.fetch(name, name) }
          end

          def short_names
            forks = @names.select { |old, _| old.include?(Parentage::MARK) }
            forks.to_h { |old, new| [last_fork(old), last_fork(new)] }
          end

          def last_fork(name)
            name.split(Parentage::MARK).last
          end

          def row_path(path)
            return path unless moves? && @files.identical?(
              File.dirname(path),
              @home
            )

            File.join(folder_path, File.basename(path))
          end

          def read(path) = @files.read(path, encoding: 'UTF-8')
        end
      end
    end
  end
end
