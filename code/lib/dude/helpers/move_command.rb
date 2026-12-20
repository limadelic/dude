require_relative '../dom/assignment'
require_relative '../dom/move'
require_relative '../dom/sort'
require_relative '../dom/store'
require_relative '../loops/agents'
require_relative '../sentence'
require_relative '../silo/roster'
require_relative 'move_target'
require_relative 'selection'

module Dude
  module Helpers
    class MoveCommand
      def initialize(words, registry)
        @words = words
        @registry = registry
        @dom = Dude::Sentence.new(words).words.join(' ')
      end

      def call
        Dude::Dom::Store.new(@registry).verify!(@dom)
        moved = pending.select { |silo| move(silo) }
        Dude::Dom::Sort.new(@dom).call if moved.any?
      end

      private

      def pending
        names = Selection.new(@words, @registry).all_names
        mine, others = names.map { |name| target(name) }
          .partition { |silo| silo.id == ENV['CLAUDE_CODE_SESSION_ID'] }
        others + mine
      end

      def target(name)
        row = @registry.roster[name]
        return MoveTarget.new(name, row['id'], row['dom']) if row

        live = agents.find { |agent| agent['name'] == name }
        MoveTarget.new(name, live['sessionId'], assignment.dom_of(live))
      end

      def agents = @agents ||= Dude::Loops::Agents.new.rows('--all')

      def assignment
        @assignment ||= Dude::Dom::Assignment.new(
          Dude::Dom::Store.new(@registry).load
        )
      end

      def move(silo)
        return puts("#{silo.name} is in #{@dom} already") if silo.dom == @dom

        Dude::Dom::Move.new(@dom, silo.name).call
        set_row(silo.name)
        puts "moved #{silo.name}: #{label(silo.dom)} → #{label(@dom)}"
        true
      end

      def set_row(name)
        return unless @registry.roster.key?(name)

        Dude::Silo::Roster.new.move('silos', name, @dom)
      end

      def label(dom)
        return 'no dom' unless dom

        @registry.doms.dig(dom, 'label').to_s.delete_prefix('~/')
      end
    end
  end
end
