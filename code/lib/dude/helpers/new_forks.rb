require_relative '../dudes/birth/name_taken'
require_relative '../dudes/parentage'
require_relative '../dudes/roster'
require_relative '../dudes/sleep/parked'
require_relative '../loops/agents'

module Dude
  module Helpers
    class NewForks
      def initialize(
        dudes, suffix, registry,
        agents: Loops::Agents.new, roster: Dude::Dudes::Roster.new,
        parked: Dude::Dudes::Sleep::Parked.new
      )
        @dudes, @suffix, @registry = dudes, suffix, registry
        @roster, @parked = roster, parked
        @live = agents.rows('--all')
      end

      def call = @dudes.reject { |dude| fork(dude) }

      private

      def fork(dude)
        name = "#{dude.name} ⑂ #{@suffix}"
        return refuse(dude) if parentage.fork?(dude.name)
        return taken(name) if taken?(name)

        add(dude, name)
      end

      def add(dude, name)
        @roster.add('silos', name, row(dude))
        puts "made: #{name}"
        true
      end

      def taken?(name)
        Dude::Dudes::Birth::NameTaken.new(name, @registry, @live, @parked).call
      end

      def taken(name)
        warn "failed: #{name} is there already"
        false
      end

      def refuse(dude)
        warn "failed: #{dude.name} is a fork"
        false
      end

      def row(dude)
        { 'dom' => dude.dom, 'parent' => dude.name, 'fork' => @suffix }.compact
      end

      def parentage = Dude::Dudes::Parentage.new(@registry.roster)
    end
  end
end
