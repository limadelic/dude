require_relative '../../dom/assignment'
require_relative '../../dom/store'
require_relative '../../env'
require_relative '../../loops/agents'
require_relative '../../dudes/aside'
require_relative '../../dudes/parentage'
require_relative '../../dudes/sleep/parked'
require_relative '../../refusal'
require_relative 'known_target'
require_relative '../lookup'
require_relative 'move_target'
require_relative '../selection'

module Dude
  module Helpers
    def self.the_targets = Target.the_targets

    module Target
      def self.targets(...) = Targets.new(...)
      def self.the_targets = Targets

      class Targets
        include Dom
        Agents = Loops::Agents
        Parked = Dudes::Sleep::Parked

        def initialize(words, registry, takeover: true)
          @words = words
          @registry = registry
          @takeover = takeover
        end

        def call
          refuse_all
          Dudes.aside.takeover(@registry, @words) if @takeover
          mine, others = names.map { |name| target(name) }
            .partition { |dude| dude.id == Env.session }
          others + mine
        end

        private

        def names = Selection.new(@words, @registry).all_names

        def refuse_all = names.each { |name| refuse_many(name) }

        def target(name)
          row = @registry.roster[name]
          return known_target(name, row) if row

          live = live_of(name)
          return parked(name) unless live

          live_target(name, live)
        end

        def known_target(name, row)
          KnownTarget.new(lookup, @registry.parentage).of(name, row)
        end

        def live_target(name, live)
          MoveTarget.new(name, live['sessionId'], assignment.dom_of(live))
        end

        def live_of(name)
          rows = agents.select { |agent| agent['name'] == name }
          running = rows.reject { |agent| agent['state'] == 'stopped' }
          running.first || rows.first
        end

        def refuse_many(name)
          running = agents.count do |agent|
            agent['name'] == name && agent['state'] != 'stopped'
          end
          raise Refusal, "more than one dude named #{name}" if running > 1
        end

        def parked(name)
          row = Parked.new.read.fetch(name)
          MoveTarget.new(name, row['id'], nil)
        end

        def agents = @agents ||= Agents.new.rows('--all')

        def lookup = @lookup ||= Lookup.new(agents)

        def assignment
          @assignment ||= Assignment.new(
            Store.new(@registry).load
          )
        end
      end
    end
  end
end
