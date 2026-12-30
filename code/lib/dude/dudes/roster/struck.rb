require_relative '.'
require_relative '../moves/trash/bin'

module Dude
  module Dudes
    class Roster
      class Struck
        Bin = Dudes::Moves::Trash::Bin

        def initialize(registry)
          @registry = registry
        end

        def drop(name)
          [*forks(name), name].each { |dude| trash(dude) }
        end

        private

        def trash(dude)
          Bin.new(dude, @registry.removed_rows.dig(dude, 'id')).call
        end

        def forks(name)
          @registry.removed_rows.select { |_, row| row['parent'] == name }.keys
        end
      end
    end
  end
end
