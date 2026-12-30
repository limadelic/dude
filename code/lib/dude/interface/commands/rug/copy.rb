require_relative '../../../files'
require_relative '../../../env'
require_relative '../../../terminal'

module Dude
  module Interface
    module Commands
      class Rug
        class Copy
          HAVE = 'there is a global already, nothing copied'

          def initialize(source, missing)
            @source = source
            @missing = missing
          end

          def run
            Terminal.abort HAVE if here?
            Terminal.abort @missing unless @source.present?
            Files.mkdir_p(File.dirname(path))
            Files.replace(path, @source.text)
            Terminal.puts 'copied: global'
          end

          private

          def path = File.join(Env.claude, 'CLAUDE.md')

          def here? = Files.exist?(path) || Files.symlink?(path)
        end
      end
    end
  end
end
