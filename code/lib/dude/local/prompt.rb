require_relative '../eli'

module Dude
  module Local
    module Prompt
      TASK = "Each Asks line is N TAB a message from the human. " \
             "Reply one line per message: N TAB R or - TAB the cleaned " \
             "message. Reply an empty text for a message with no content. " \
             "Then reply the line === LOCAL === and the edits to the " \
             "Local, one per line: ADD <key>: <clean words> for each R, " \
             "CUT <exact line> for a stale or done line, RILEY N or " \
             "RILEY+ N for the riley. Reply nothing else."

      def self.text
        [TASK, *Dude::Eli.rules('local')].join("\n")
      end
    end
  end
end
