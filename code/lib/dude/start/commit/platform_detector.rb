require_relative '../../terminal'

module Dude
  module Start
    module Commit
      class PlatformDetector
        EXTENSION_MAP = {
          '.rb' => :ruby,
          '.ex' => :elixir,
          '.exs' => :elixir,
          '.cs' => :dotnet,
          '.ts' => :node,
          '.js' => :node
        }

        def self.detect(files)
          Terminal.abort 'TCR requires at least one file' if files.empty?

          platforms = files.map { |file| platform_for(file) }

          check_same(platforms)

          platforms.first
        end

        private

        def self.platform_for(file)
          extension = File.extname(file)
          EXTENSION_MAP[extension] ||
            Terminal.abort(
              'TCR only supports .rb, .ex, .exs, .cs, .ts, .js files'
            )
        end

        def self.check_same(platforms)
          return if platforms.uniq.size == 1

          Terminal.abort 'TCR files must be the same platform'
        end
      end
    end
  end
end
