require_relative '../relocate/rename'
require_relative '../../../files'

module Dude
  module Dudes
    module Moves
      class Rename
        class Folder
          RelocateRename = Dude::Dudes::Moves::Relocate::Rename

          def initialize(home, names, shared)
            @home = home
            @names = names
            @shared = shared
          end

          def homes = move ? move.homes : {}

          def agents = move ? move.agents : {}

          def blocked?
            here? && exists?(homes)
          end

          def call = (move.call if here?)

          private

          def here? = !@home.nil? && Files.exist?(@home)

          def exists?(map) = map.values.any? { |path| Files.exist?(path) }

          def move
            return unless @home

            @move ||= RelocateRename.new(@home, @names, @shared)
            @move if here? || exists?(@move.homes)
          end
        end
      end
    end
  end
end
