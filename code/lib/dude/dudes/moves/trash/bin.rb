require_relative '../../../start/uninstall/git_check'
require_relative '../../parentage'
require_relative '../../place'
require_relative '../../roster'
require_relative '../../sleep/parked'
require_relative 'out'
require_relative 'fork_files'
require_relative 'stay'
require_relative 'fork_local'

module Dude
  module Dudes
    module Moves
      class Trash
        class Bin
          Out = Trash::Out
          Rows = Trash::Rows
          Stay = Trash::Stay
          ForkLocal = Trash::ForkLocal
          MARK = Parentage::MARK
          ForkFiles = Trash::ForkFiles
          Parked = Dudes::Sleep::Parked
          Uninstall = Start::Uninstall
          Git = Uninstall::GitCheck

          def initialize(name, id, git = Git.new)
            @name = name
            @id = id
            @git = git
          end

          def call
            ForkFiles.new(@name, home).call
            put
            Roster.new.drop('dudes', @name)
            Parked.new.forget(@name)
          end

          private

          def put
            Out.new(@name, @id, row, off, home).put
            Stay.new(@name, home, folder).call if home
            take_local
          end

          def take_local
            parent, fork = @name.split(MARK, 2)
            return unless fork

            home = Roster.new.row('dudes', parent)&.dig('home')
            ForkLocal.new(home).take(fork, folder) if home
          end

          def row = Roster.new.row('dudes', @name) || Parentage.row(@name, @id)

          def off = Parked.new.read[@name]

          def folder = Rows.new.folder(@id || @name)

          def home
            dir = row['home']
            dir if dir && Place.make(File.dirname(dir, 3), @name) == dir &&
              Roster.new.sharers(dir) == [@name] && !@git.tracked?(dir)
          end
        end
      end
    end
  end
end
