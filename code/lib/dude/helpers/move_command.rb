require_relative '../dom/move'
require_relative '../dom/sort'
require_relative '../dom/store'
require_relative '../sentence'
require_relative '../silo/roster'
require_relative 'targets'

module Dude
  module Helpers
    class MoveCommand
      def initialize(words, registry)
        @words = words
        @registry = registry
        @dom = target(Dude::Sentence.new(words).words)
      end

      def call
        Dude::Dom::Store.new(@registry).verify!(@dom)
        moved = Targets.new(@words, @registry).call.select { |silo| move(silo) }
        Dude::Dom::Sort.new(@dom).call if moved.any?
      end

      private

      def target(words)
        return words.join(' ') unless words.first == 'dom' && words.size > 1

        words.drop(1).map { |word| word == 'fork' ? '⑂' : word }.join(' ')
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
