require_relative '../dudes/birth/name_taken'
require_relative '../dudes/parentage'
require_relative '../dudes/roster'
require_relative '../loops/agents'

module Dude
  module Helpers
    class NewForks
      def initialize(dudes, suffix, registry)
        @dudes = dudes
        @suffix = suffix
        @registry = registry
        @live = Loops::Agents.new.rows('--all')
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
        Dude::Dudes::Roster.new.add('silos', name, row(dude))
        puts "made: #{name}"
        true
      end

      def taken?(name)
        Dude::Dudes::Birth::NameTaken.new(name, @registry, @live).call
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
