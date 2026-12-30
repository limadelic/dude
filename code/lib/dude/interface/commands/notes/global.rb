require_relative '../../../env'
require_relative 'document'
require_relative '../../../local/path'

module Dude
  module Interface
    module Commands
      module Notes
        class Global
          Path = Local::Path
          FILE = 'CLAUDE.md'

          def initialize(path = File.join(Env.claude, FILE))
            @path = path
          end

          def run(words)
            missing = 'no global yet, write your rules in ~/.claude/CLAUDE.md'
            unreadable = 'cannot read the global CLAUDE.md'
            Document.new(file, missing, unreadable).run(words)
          end

          def section?(words, whole: false)
            Document.new(file, '', '').found?(words, whole:)
          end

          def take(words) = Document.new(file, '', '').take(words)

          private

          def file = Path.new(@path)
        end
      end
    end
  end
end
