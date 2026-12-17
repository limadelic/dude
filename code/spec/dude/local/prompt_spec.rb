require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/prompt'

describe Dude::Local::Prompt do
  describe 'PROMPT' do
    let(:text) do
      "Each Asks line is N TAB a message from the human. " \
      "Reply one line per message: N TAB R or - TAB the message " \
      "cleaned: no swearing, speech-to-text spelling fixed, same " \
      "meaning. Reply an empty text for a message with no content. " \
      "R = an order, a spec, a rule, or a yes or no on a design, " \
      "that must still hold after this session. Not R: an ack, a " \
      "continue, a hold on, a question, swearing alone. If you are " \
      "not sure, tag R. " \
      "Then reply the line === LOCAL === and the edits to the " \
      "Local, one per line. For each R: ADD <key>: <clean words>. " \
      "The key is a short topic of 1 to 3 words. Use an existing " \
      "key of the Local when the ruling is on that topic, so that " \
      "it replaces that line. Keep the meaning of the new ruling, " \
      "and keep the old meaning only when the new one does not " \
      "replace it. CUT <exact line> for a line that is stale or " \
      "done. RILEY N when message N names the one main thing to " \
      "work on. RILEY+ N when it adds to the current riley. At " \
      "most one RILEY line. Reply nothing else."
    end

    it 'is the compact prompt, one paragraph' do
      expect(Dude::Local::Prompt::PROMPT).to eq(text)
    end
  end
end
