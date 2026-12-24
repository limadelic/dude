require_relative 'parked'
require_relative '../loops/agents'

module Dude
  module Silo
    class Known
      def initialize(registry)
        @registry = registry
      end

      def names
        (live - @registry.removed) | @registry.known | Parked.new.read.keys
      end

      private

      def live
        Dude::Loops::Agents.new.rows('--all').filter_map { |row| row['name'] }
      end
    end
  end
end
