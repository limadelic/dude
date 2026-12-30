require_relative 'bundle'
require_relative 'check'

module Dude
  module Start
    module Commit
      class TestsRunner
        COMMANDS = {
          ruby: ->(files) { [*Bundle.new.prefix, 'rspec', *files] },
          elixir: ->(files) { ['mix', 'test', *files] },
          dotnet: ->(_files) { %w[dotnet test] },
          node: ->(_files) { %w[npm test] }
        }

        def initialize(files, platform = :ruby)
          @files = files
          @platform = platform
        end

        def pass?
          Check.new(COMMANDS[@platform].call(@files)).pass?
        end
      end
    end
  end
end
