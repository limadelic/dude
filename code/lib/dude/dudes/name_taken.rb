require_relative 'parked'

module Dude
  module Dudes
    class NameTaken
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

      private

      def live?
        @live.any? { |row| row['name'] == @name }
      end
    end
  end
end
