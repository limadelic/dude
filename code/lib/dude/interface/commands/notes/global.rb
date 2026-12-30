require_relative '../../../env'
require_relative 'document'

module Dude
  module Interface
    module Commands
      module Notes
        class Global
          FILE = 'CLAUDE.md'

          def initialize(path = File.join(Env.claude, FILE))
            @path = path
          end

          def run(words)
            missing = 'no global yet, write your rules in ~/.claude/CLAUDE.md'
            unreadable = 'cannot read the global CLAUDE.md'
            Document.new(@path, missing, unreadable).run(words)
          end

          def section?(words) = Document.new(@path, '', '').found?(words)
        end
      end
    end
  end
end
