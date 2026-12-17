require_relative '../eli'

module Dude
  module Local
    module Prompt
      TASK = "Each Asks line is N TAB a message from the human. " \
             "Reply one line per message: N TAB R or - TAB the message " \
             "cleaned: no swearing, speech-to-text spelling fixed, same " \
             "meaning. Reply an empty text for a message with no content. " \
             "R = an order, a spec, a rule, or a yes or no on a design, " \
             "that must still hold after this session. Not R: an ack, a " \
             "continue, a hold on, a question, swearing alone. If you are " \
             "not sure, tag R. " \
             "Then reply the line === LOCAL === and the edits to the " \
             "Local, one per line: ADD <key>: <clean words> for each R, " \
             "CUT <exact line> for a stale or done line, RILEY N or " \
             "RILEY+ N for the riley. Reply nothing else."

      def self.text
        [TASK, *rules].join("\n")
      end

      def self.rules
        Dude::Eli.rules('local').reject { |line| line.start_with?('eli:') }
      end
    end
  end
end
