require_relative 'bundle'
require_relative 'check'

module Dude
  module Start
    module Commit
      class Linter
        COMMANDS = {
          ruby: ->(files) { [*Bundle.new.prefix, 'rubocop', *files] },
          elixir: ->(files) { ['mix', 'credo', *files] },
          dotnet: ->(_files) { %w[dotnet format --verify-no-changes] },
          node: ->(_files) { %w[npm run lint] }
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
