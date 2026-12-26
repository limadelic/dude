require_relative '../dom/move'
require_relative '../dudes/rename'
require_relative '../dudes/aside'
require_relative '../refusal'

module Dude
  module Helpers
    class MoveCheck
      def initialize(registry, dom, words)
        @registry = registry
        @dom = dom
        @words = words
      end

      def dudes(dudes)
        dudes.each { |dude| check(dude, []) }
      end

      def rename(dudes, name)
        renamer = Dude::Dudes::Rename.new(dudes, name, @registry)
        renamer.check
        clash = Dude::Dudes::Aside.plan(@registry, @words).map(&:last)
        return renamer unless clash.include?(name)

        raise Refusal, "failed: #{name} is there already"
      end

      def forks(dude)
        @registry.roster.filter_map do |name, row|
          next unless row['parent'] == dude.name && row['dom'] == dude.dom
          next if row['removed']

          MoveTarget.new(name, row['id'], row['dom'])
        end
      end

      private

      def check(dude, seen)
        return if seen.include?(dude.name) || dude.dom == @dom

        seen << dude.name
        Dude::Dom::Move.new(@dom, dude.name).check
        forks(dude).each { |fork| check(fork, seen) }
      end
    end
  end
end
