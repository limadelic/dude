require_relative '../dom/assignment'
require_relative '../dom/store'
require_relative '../loops/agents'
require_relative '../dudes/aside'
require_relative '../dudes/parentage'
require_relative '../dudes/sleep/parked'
require_relative '../refusal'
require_relative 'lookup'
require_relative 'move_target'
require_relative 'selection'

module Dude
  module Helpers
    class Targets
      def initialize(words, registry, takeover: true, lookup: nil)
        @words = words
        @registry = registry
        @takeover = takeover
        @lookup = lookup
      end

      def call
        refuse_all
        Dude::Dudes::Aside.takeover(@registry, @words) if @takeover
        mine, others = names.map { |name| target(name) }
          .partition { |dude| dude.id == ENV['CLAUDE_CODE_SESSION_ID'] }
        others + mine
      end

      private

      def names = Selection.new(@words, @registry).all_names

      def refuse_all = names.each { |name| refuse_many(name) }

      def target(name)
        row = @registry.roster[name]
        return known(name, row) if row

        live = live_of(name)
        return parked(name) unless live

        MoveTarget.new(name, live['sessionId'], assignment.dom_of(live))
      end

      def known(name, row)
        dom = @registry.parentage.dom(name)
        MoveTarget.new(name, lookup.id(name, row), dom)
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
        row = Dude::Dudes::Sleep::Parked.new.read.fetch(name)
        MoveTarget.new(name, row['id'], nil)
      end

      def agents = @agents ||= Dude::Loops::Agents.new.rows('--all')

      def lookup = @lookup ||= Lookup.new(agents)

      def assignment
        @assignment ||= Dude::Dom::Assignment.new(
          Dude::Dom::Store.new(@registry).load
        )
      end
    end
  end
end
