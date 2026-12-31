module Dude
  class Minion
    module Bash
      class Watcher
        MARK = '(dude minion timer '
        SENTENCE = 'time is up for this command, take a smaller one'
        TRAP = "trap 'echo \"#{SENTENCE}\" >&2; exit 143' TERM"

        def self.wrap(text, secs)
          "#{TRAP}\n(dude minion timer #{secs} $$ >/dev/null 2>&1 &)\n#{text}"
        end
      end
    end
  end
end
