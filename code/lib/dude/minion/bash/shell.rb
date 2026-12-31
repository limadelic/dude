require_relative 'unquoted'

module Dude
  class Minion
    module Bash
      class Shell
        BACKGROUND = 'no shell in the background for a minion: ' \
                     'run it in the foreground, or report'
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
          AMP.match?(Unquoted.new(command).call)
        end

        def command = @data.dig('tool_input', 'command').to_s
      end
    end
  end
end
