require_relative '../../claude/failure/missing'
require_relative '../sleep/parked'
require_relative '../moves/aside'
require_relative '../roster/off'
require_relative '../parentage'
require_relative '../../claude/agents'

module Dude
  module Dudes
    module Lists
      class Known
        Agents = Claude::Agents
        Aside = Dudes::Moves::Aside
        Off = Dudes::Roster::Off
        Parked = Sleep::Parked
        Missing = Claude::Failure::Missing
        Parentage = Dudes::Parentage

        def self.pool(registry)
          new(registry).pool
        rescue Missing
          registry.known
        end

        def initialize(registry, off = Off.new)
          @registry = registry
          @off = off
        end

        def names
          live | @registry.known | Parked.new.read.keys
        end

        def dude?(name)
          @registry.roster.key?(name) || names.include?(name)
        rescue Missing
          false
        end

        def answers?(name)
          Parentage.new(@registry.roster).answering(name).any? || dude?(name)
        end

        def pool
          names - hidden
        end

        def dudes = @registry.roster.reject { |_, row| row['fork'] }.keys

        def removed = @registry.removed

        def hidden
          removed.select do |name|
            rows = agents.select { |row| row['name'] == name }
            rows.all? { |row| Aside.hidden?(@registry, agents, row) }
          end
        end

        def live
          agents.reject { |row| @off.off?(row['sessionId']) }
            .filter_map { |row| row['name'] }
        end

        def agents
          @agents ||= Agents.new.rows('--all')
        end
      end
    end
  end
end
