require 'shellwords'
require_relative '../../env'

module Dude
  class Minion
    module Bash
      class Watcher
        MARK = ' minion timer '
        SENTENCE = 'time is up for this command, take a smaller one'
        TRAP = "trap 'echo \"#{SENTENCE}\" >&2; exit 143' TERM"

        def self.wrap(text, secs)
          bin = Shellwords.escape(Env.bin)
          "#{TRAP}\n(#{bin}#{MARK}#{secs} $$ >/dev/null 2>&1 &)\n#{text}"
        end
      end
    end
  end
end
