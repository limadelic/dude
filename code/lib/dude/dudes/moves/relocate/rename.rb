require_relative '../../../files'
require_relative '../../place'
require_relative '../../roster/listener'

module Dude
  module Dudes
    module Moves
      module Relocate
        class Rename
          Listener = Roster::Listener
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
            Listener.for(:rename).new(@home, target, @names).call
            homes.each { |from, to| Files.mv(from, to) }
          end

          private

          def target = moves? ? folder_path : nil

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
            !@shared && Place.home?(@home) &&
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

          def read(path) = Files.read(path, encoding: 'UTF-8')
        end
      end
    end
  end
end
