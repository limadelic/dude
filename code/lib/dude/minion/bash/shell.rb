require_relative '../../local/gate/heredoc'

module Dude
  class Minion
    module Bash
      class Shell
        Heredoc = Local::Gate::Heredoc
        BACKGROUND = 'no shell in the background for a minion: ' \
                     'run it in the foreground, or report'
        COMMENT = /(?<![^\s;&|()])#[^\n]*/
        PART = /#{COMMENT}|\\.|"(?:\\.|[^"\\])*"|'[^']*'|[^'"\\#]+|./m
        AMP = /(?<![&<>|])&(?![&>])/

        def initialize(data)
          @data = data
        end

        def reason
          BACKGROUND if background?
        end

        private

        def background?
          @data['tool_name'] == 'Bash' && (flag? || amp?)
        end

        def flag?
          @data.dig('tool_input', 'run_in_background') == true
        end

        def amp?
          AMP.match?(unquoted)
        end

        def unquoted
          command.scan(PART).reject { |part| part.match?(/\A["'\\#]/) }.join
        end

        def command
          Heredoc.new(@data.dig('tool_input', 'command').to_s).call
        end
      end
    end
  end
end
