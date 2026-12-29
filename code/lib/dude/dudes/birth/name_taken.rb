require_relative '../sleep/parked'

module Dude
  module Dudes
    module Birth
      def self.name_taken(...) = NameTaken.new(...)

      class NameTaken
        Parked = Sleep::Parked

        def initialize(name, registry, live, parked = Parked.new)
          @name = name
          @registry = registry
          @live = live
          @parked = parked
        end

        def call
          @registry.roster.key?(@name) || @registry.removed.include?(@name) ||
            live? || @parked.read.key?(@name)
        end

        def stored
          names.find { |name| name != @name && name.casecmp?(@name) }
        end

        private

        def live?
          @live.any? { |row| row['name'] == @name }
        end

        def names
          @registry.roster.keys + @registry.removed + live_names +
            @parked.read.keys
        end

        def live_names = @live.filter_map { |row| row['name'] }
      end
    end
  end
end
