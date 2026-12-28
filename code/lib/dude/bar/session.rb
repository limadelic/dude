require_relative '../env'
require_relative '../grammar/default_name'
require_relative '../helpers/registry'
require_relative '../helpers/target/targets'

module Dude
  class Bar
    class Session
      KEY = 'CLAUDE_CODE_SESSION_ID'

      def initialize(targets: Helpers.the_targets)
        @targets = targets
      end

      def id = Env[KEY] || dude&.id

      def who = Env[KEY] ? 'this session' : 'dude'

      def of(name) = find([Filters.named, name]).id

      private

      def dude = find(Grammar.target)

      def find(words)
        registry = Helpers.registry.loaded
        @targets.new(words, registry, takeover: false).call.first
      end
    end
  end
end
