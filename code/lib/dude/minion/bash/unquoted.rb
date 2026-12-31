require_relative '../../local/gate/heredoc'
require_relative '../../local/gate/quotes'

module Dude
  class Minion
    module Bash
      class Unquoted
        Heredoc = Local::Gate::Heredoc
        Quotes = Local::Gate::Quotes
        PAREN = Quotes::PAREN
        PART = Quotes::PART
        SUBSTITUTION = /(?<!\\)\$#{PAREN}|(?<!\\)`[^`]*`/

        def initialize(command)
          @command = command
        end

        def call
          Heredoc.new(@command).call.scan(PART).map { piece(_1) }.join
        end

        private

        def piece(part)
          return part if part.match?(/\A[^'"\\#]/)
          return '' if part.start_with?('#') || part == "\\\n"

          quoted(part)
        end

        def quoted(part)
          subs = part.start_with?('"') ? part.scan(SUBSTITUTION).join : ''
          subs.empty? ? 'x' : subs
        end
      end
    end
  end
end
