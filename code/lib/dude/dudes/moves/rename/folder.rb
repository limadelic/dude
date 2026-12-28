require_relative '../relocate/rename'
require_relative '../../../files'

module Dude
  module Dudes
    module Moves
      class Rename
        class Folder
          def initialize(home, names, shared)
            @home = home
            @names = names
            @shared = shared
          end

          def homes = move ? move.homes : {}

          def agents = move ? move.agents : {}

          def blocked?
            homes.values.any? { |path| Files.exist?(path) }
          end

          def call = move&.call

          private

          def move
            return unless @home && Files.exist?(@home)

            @move ||= Relocate::Rename.new(@home, @names, @shared)
          end
        end
      end
    end
  end
end
