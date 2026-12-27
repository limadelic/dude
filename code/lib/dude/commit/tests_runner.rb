module Dude
  module Commit
    class TestsRunner
      COMMANDS = {
        ruby: ->(files) { "bundle exec rspec #{files.join(' ')}" },
        elixir: ->(files) { "mix test #{files.join(' ')}" },
        dotnet: ->(_files) { "dotnet test" },
        node: ->(_files) { "npm test" }
      }

      def initialize(files, platform = :ruby, shell: Kernel)
        @files = files
        @platform = platform
        @shell = shell
      end

      def pass?
        command = COMMANDS[@platform].call(@files)
        @shell.system("#{command} > /dev/null 2>&1")
      end
    end
  end
end
