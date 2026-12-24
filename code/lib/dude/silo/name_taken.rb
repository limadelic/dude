module Dude
  module Silo
    class NameTaken
      def initialize(name, registry, live)
        @name = name
        @registry = registry
        @live = live
      end

      def call
        @registry.roster.key?(@name) || @registry.removed.include?(@name) ||
          live?
      end

      private

      def live?
        @live.any? { |row| row['name'] == @name }
      end
    end
  end
end
