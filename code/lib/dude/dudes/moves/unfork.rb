require_relative '../../files'
require_relative '../roster'
require_relative '../roster/listener'
require_relative '../home'
require_relative '../place'
require_relative 'trash/fork/notes'
require_relative 'trash/fork/words'

module Dude
  module Dudes
    module Moves
      class Unfork
        Listener = Roster::Listener
        ForkNotes = Trash::Fork::Notes
        ForkWords = Trash::Fork::Words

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
          folder
        end

        private

        def fork? = @row&.key?('fork') && !@new.include?('⑂')

        def files
          return unless folder

          heir.aside
          words.aside
          make
          settle
        end

        def settle
          heir.move
          words.move
          ForkNotes.new(@name).move(@row['id']) if @row['id']
        end

        def words
          @words ||= ForkWords.new(@row['id'], parent, @new, @dom, folder)
        end

        def folder = @dom ? home.path : beside

        def beside
          row = @registry.parentage.row_of(parent)
          parent_home = row&.dig('home')
          Place.make(Place.start(parent_home), @new) if parent_home
        end

        def make
          return Files.mkdir_p(folder) unless @dom

          home.make unless Files.exist?(home.path)
        end

        def heir
          @heir ||= Listener.for(:unfork).new(parent, fork_name, folder, @new)
        end

        def parent = @row['parent']
        def fork_name = @row['fork']

        def home
          @home ||= Home.new(@registry.doms.dig(@dom, 'path'), @dom, @new)
        end
      end
    end
  end
end
