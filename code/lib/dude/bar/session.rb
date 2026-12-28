require_relative '../env'
require_relative '../grammar/default_name'
require_relative '../helpers/registry'
require_relative '../helpers/target/targets'

module Dude
  class Bar
    class Session
      KEY = 'CLAUDE_CODE_SESSION_ID'

      def initialize(env: Env, targets: Helpers::Target::Targets)
        @env = env
        @targets = targets
      end

      def id = @env[KEY] || dude&.id

      def who = @env[KEY] ? 'this session' : 'dude'

      def of(name) = find([Filters::NAMED, name]).id

      private

      def dude = find(Grammar::DefaultName::TARGET)

      def find(words)
        registry = Helpers::Registry.loaded
        @targets.new(words, registry, takeover: false).call.first
      end
    end
  end
end
