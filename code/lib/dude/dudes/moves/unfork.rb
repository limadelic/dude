require_relative '../../files'
require_relative '../../local/resolver'
require_relative 'bak'
require_relative '../home'
require_relative '../roster'

module Dude
  module Dudes
    module Moves
      class Unfork
        Resolver = Local::Resolver

        def initialize(name, new_name, dom, registry)
          @new = new_name
          @dom = dom
          @registry = registry
          @row = registry.roster[name]
        end

        def call
          return unless fork?

          files
          Roster.new.unfork('dudes', @new, home_path)
        end

        private

        def fork? = @row&.key?('fork') && !@new.include?('⑂')

        def files
          return unless @dom

          local? ? move_local : make
        end

        def home_path = @dom && home.path

        def local? = Files.exist?(local)

        def make
          home.make unless Files.exist?(home.path)
        end

        def move_local
          Bak.aside(own)
          make
          Files.mv(local, own)
        end

        def home
          @home ||= Home.new(@registry.doms.dig(@dom, 'path'), @dom, @new)
        end

        def own = File.join(home.path, 'CLAUDE.local.md')

        def local
          parent = @registry.roster.dig(@row['parent'], 'home')
          @local ||= Resolver.fork_path(parent, @row['fork'])
        end
      end
    end
  end
end
