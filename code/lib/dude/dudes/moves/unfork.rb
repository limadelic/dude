require_relative '../../files'
require_relative '../roster'
require_relative '../roster/listener'
require_relative '../home'
require_relative '../sleep/trash/fork_files'

module Dude
  module Dudes
    module Moves
      class Unfork
        Listener = Roster::Listener
        ForkFiles = Sleep::Trash::ForkFiles

        def initialize(name, new_name, dom, registry)
          @name = name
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

          heir.aside
          make
          heir.move
          ForkFiles.new(@name).move(@row['id']) if @row['id']
        end

        def home_path = @dom && home.path

        def make
          home.make unless Files.exist?(home.path)
        end

        def heir
          @heir ||= Listener.for(:unfork).new(parent, @row['fork'], home.path)
        end

        def parent = @row['parent']

        def home
          @home ||= Home.new(@registry.doms.dig(@dom, 'path'), @dom, @new)
        end
      end
    end
  end
end
