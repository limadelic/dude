require_relative '../../local/gate/heredoc'

module Dude
  class Minion
    module Bash
      class Unquoted
        Heredoc = Local::Gate::Heredoc
        COMMENT = /(?<![^\s;&|()])#[^\n]*/
        PART = /#{COMMENT}|\\.|"(?:\\.|[^"\\])*"|'[^']*'|[^'"\\#]+|./m
        SUBSTITUTION = /(?<!\\)\$\([^()]*\)|(?<!\\)`[^`]*`/

        def initialize(command)
          @command = command
        end

        def call
          Heredoc.new(@command).call.scan(PART).map { piece(_1) }.join
        end

        private

        def piece(part)
          return part.scan(SUBSTITUTION).join if part.start_with?('"')

          part.match?(/\A['\\#]/) ? '' : part
        end
      end
    end
  end
end
