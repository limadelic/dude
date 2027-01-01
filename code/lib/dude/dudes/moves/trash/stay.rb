require_relative '../../../files'
require_relative '../../roster'
require_relative '../../birth/forks/local_path'

module Dude
  module Dudes
    module Moves
      class Trash
        class Stay
          LocalPath = Dudes::Birth::Forks::LocalPath

          def initialize(name, home, folder, roster = Roster.new)
            @name = name
            @home = home
            @folder = folder
            @roster = roster
          end

          def call
            @roster.forks(@name).each { |row| back(row['fork']) }
          end

          private

          def back(fork)
            from = LocalPath.path(File.join(@folder, 'home'), fork)
            to = LocalPath.path(@home, fork)
            return unless Files.exist?(from) && !Files.exist?(to)

            Files.mkdir_p(@home)
            Files.mv(from, to)
          end
        end
      end
    end
  end
end
