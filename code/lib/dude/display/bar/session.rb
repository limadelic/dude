require_relative '../../grammar/default_name'
require_relative '../../helpers'
require_relative '../../helpers/target/targets'

module Dude
  module Display
    class Bar
      class Session
        KEY = 'CLAUDE_CODE_SESSION_ID'

        def initialize(env: ENV, targets: Helpers::Target::Targets)
          @env = env
          @targets = targets
        end

        def id = @env[KEY] || dude&.id

        def who = @env[KEY] ? 'this session' : 'dude'

        private

        def dude
          @targets.new(
            Grammar::DefaultName::TARGET, Helpers.registry, takeover: false
          ).call.first
        end
      end
    end
  end
end
