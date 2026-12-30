require_relative '../roster'

module Dude
  module Dudes
    class Roster
      class Struck
        def initialize(registry)
          @registry = registry
        end

        def drop(name)
          forks(name).each { |fork| Roster.new.drop('dudes', fork) }
          Roster.new.drop('dudes', name)
        end

        private

        def forks(name)
          @registry.removed_rows.select { |_, row| row['parent'] == name }.keys
        end
      end
    end
  end
end
