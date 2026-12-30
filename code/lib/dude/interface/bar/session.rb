require_relative '../../env'
require_relative '../grammar/names/default_name'
require_relative '../../helpers/registry'
require_relative '../target/targets'

module Dude
  module Interface
    class Bar
      class Session
        NAMED = Filters::NAMED
        LOADED = Helpers::Registry::LOADED
        Targets = Interface::Target::Targets
        include Grammar::Names
        TARGET = DefaultName::TARGET

        KEY = 'CLAUDE_CODE_SESSION_ID'

        def initialize(targets: Targets)
          @targets = targets
        end

        def id = Env[KEY] || dude&.id

        def who = Env[KEY] ? 'this session' : 'dude'

        def of(name) = find([NAMED, name]).id

        private

        def dude = find(TARGET)

        def find(words)
          registry = LOADED
          @targets.new(words, registry, takeover: false).call.first
        end
      end
    end
  end
end
