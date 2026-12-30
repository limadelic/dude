require_relative '../../dudes/dom/assignment'
require_relative '../../dudes/dom/store'
require_relative '../../env'
require_relative '../../claude/agents'
require_relative '../../dudes/moves/aside'
require_relative '../../dudes/parentage'
require_relative '../../dudes/sleep/parked'
require_relative '../../refusal'
require_relative '../../grammar/sentence'
require_relative 'known_target'
require_relative '../../dudes/lookup'
require_relative '../../dudes/moves/move_target'
require_relative 'selection'

module Dude
  module Interface
    module Target
      class Targets
        include Dudes::Dom
        Agents = Claude::Agents
        MoveTarget = Dudes::Moves::MoveTarget
        Parked = Dudes::Sleep::Parked
        Aside = Dudes::Moves::Aside
        Sentence = Grammar::Sentence
        Lookup = Dudes::Lookup

        def initialize(words, registry, takeover: true, leave_out: false,
          dudes: nil)
          @words = words
          @registry = registry
          @takeover = takeover
          @leave_out = leave_out
          @dudes = dudes
        end

        def call
          refuse_all
          Aside.takeover(@registry, @words) if @takeover
          mine, others = names.map { |name| target(name) }
            .partition { |dude| dude.id == Env.session }
          (others + mine).reject { |dude| leave_out?(dude) }
        end

        private

        def leave_out?(dude)
          @leave_out && dude.id == Env.session && Sentence.every?(@words)
        end

        def names = @dudes || Selection.new(@words, @registry).all_names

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
