require_relative '../terminal'
require_relative '../dudes/forks/creation'
require_relative '../dudes/forks/refusal'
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
        words = refusal(dude)
        return failed(words) if words

        Dude::Dudes::Forks::Creation.of(dude, @suffix, @registry).call
      end

      def refusal(dude)
        name = "#{dude.name} ⑂ #{@suffix}"
        Dude::Dudes::Forks::Refusal.new(dude, name, @registry, @live).call
      end

      def failed(words)
        Terminal.warn words
        false
      end
    end
  end
end
