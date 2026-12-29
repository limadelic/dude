require_relative '../sleep/parked'
require_relative '../aside'
require_relative '../../loops/agents'

module Dude
  module Dudes
    def self.known(...) = Lists.known(...)
    def self.known_class = Lists.known_class

    module Lists
      def self.known(...) = Known.new(...)
      def self.known_class = Known

      class Known
        Agents = Loops::Agents
        Parked = Sleep::Parked

        def self.pool(registry)
          new(registry).pool
        rescue Claude.missing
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
          @registry.removed.select do |name|
            rows = agents.select { |row| row['name'] == name }
            rows.all? { |row| Aside.hidden?(@registry, agents, row) }
          end
        end

        def live
          agents.filter_map { |row| row['name'] }
        end

        def agents
          @agents ||= Agents.new.rows('--all')
        end
      end
    end
  end
end
