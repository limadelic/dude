require_relative 'parked'
require_relative 'aside'
require_relative '../loops/agents'

module Dude
  module Dudes
    class Known
      def self.pool(registry)
        new(registry).pool
      rescue Claude::Missing
        registry.known
      end

      def initialize(registry)
        @registry = registry
      end

      def names
        live | @registry.known | Parked.new.read.keys
      end

      def pool
        names - hidden
      end

      def hidden
        @registry.removed.reject do |name|
          Aside.held?(agents, name, @registry.removed_rows.dig(name, 'id'))
        end
      end

      def live
        agents.filter_map { |row| row['name'] }
      end

      def agents
        @agents ||= Dude::Loops::Agents.new.rows('--all')
      end
    end
  end
end
