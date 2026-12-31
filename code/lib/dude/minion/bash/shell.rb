module Dude
  class Minion
    module Bash
      class Shell
        BACKGROUND = 'no shell in the background for a minion: ' \
                     'run it in the foreground, or report'

        def initialize(data)
          @data = data
        end

        def reason
          BACKGROUND if background?
        end

        private

        def background?
          @data['tool_name'] == 'Bash' &&
            @data.dig('tool_input', 'run_in_background') == true
        end
      end
    end
  end
end
