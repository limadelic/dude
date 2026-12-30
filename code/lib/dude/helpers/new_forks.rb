require_relative '../terminal'
require_relative '../dudes/forks/creation'
require_relative '../dudes/forks/refusal'
require_relative '../claude/agents'

module Dude
  module Helpers
    class NewForks
      Forks = Dudes::Forks
      Creation = Forks::Creation
      Refusal = Forks::Refusal
      Agents = Claude::Agents

      def initialize(dudes, suffix, registry)
        @dudes = dudes
        @suffix = suffix
        @registry = registry
        @live = Agents.new.rows('--all')
      end

      def call = @dudes.reject { |dude| fork(dude) }

      private

      def fork(dude)
        words = refusal(dude)
        return failed(words) if words

        Creation.of(dude, @suffix, @registry).call
      end

      def refusal(dude)
        name = "#{dude.name} ⑂ #{@suffix}"
        Refusal.new(dude, name, @registry, @live).call
      end

      def failed(words)
        Terminal.warn words
        false
      end
    end
  end
end
