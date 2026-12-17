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
      "that must still hold after this session and that the Local " \
      "does not have yet. Not R: an ack, a continue, a hold on, a " \
      "question, swearing alone, a comment on a ruling. If you are " \
      "not sure, tag R. " \
      "Then reply the line === LOCAL === and the edits to the " \
      "Local, one per line. ADD <key>: <clean words> for each R, " \
      "one ADD per key. Reuse a key that the Local has already when " \
      "the meaning is the same, so its line is replaced. A key is " \
      "a few words with no comma. CUT <exact line> only for a line " \
      "whose key you ADD in this reply. Never cut a line that " \
      "quotes the human. RILEY N when message N names the one main " \
      "thing to work on. RILEY+ N when it adds to the current " \
      "riley. At most one RILEY line. Reply nothing else."
    end

    it 'is the compact prompt, one paragraph' do
      expect(Dude::Local::Prompt::PROMPT).to eq(text)
    end
  end
end
