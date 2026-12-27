require 'fileutils'
require_relative '../../local/resolver'
require_relative 'bak'
require_relative '../home'
require_relative '../roster'

module Dude
  module Dudes
    module Moves
      class Unfork
        def initialize(name, new_name, dom, registry)
          @new = new_name
          @dom = dom
          @registry = registry
          @row = registry.roster[name]
        end

        def call
          return unless fork?

          local? ? move_local : make
          Roster.new.unfork('silos', @new, home.path)
        end

        private

        def fork? = @row&.key?('fork') && !@new.include?('⑂')

        def local? = File.exist?(local)

        def make
          home.make unless File.exist?(home.path)
        end

        def move_local
          Bak.aside(own)
          make
          FileUtils.mv(local, own)
        end

        def home
          @home ||= Home.new(@registry.doms.dig(@dom, 'path'), @dom, @new)
        end

        def own = File.join(home.path, 'CLAUDE.local.md')

        def local
          parent = @registry.roster.dig(@row['parent'], 'home')
          @local ||= Local::Resolver.fork_path(parent, @row['fork'])
        end
      end
    end
  end
end
