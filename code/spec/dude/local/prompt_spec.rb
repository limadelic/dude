require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/prompt'

describe Dude::Local::Prompt do
  include RR::DSL

  describe 'TASK' do
    it 'holds the cleaning words' do
      expect(described_class::TASK).to include('no swearing')
      expect(described_class::TASK).to include('speech-to-text spelling fixed')
    end

    it 'holds the R definition' do
      expect(described_class::TASK).to include('R = an order, a spec, a rule')
      expect(described_class::TASK).to include('Not R: an ack, a continue')
      expect(described_class::TASK).to include('If you are not sure, tag R.')
    end

    it 'holds no LOCAL edit words' do
      expect(described_class::TASK).not_to match(/LOCAL|ADD|CUT|RILEY/)
    end

    it 'is the cleaning words only' do
      expect(described_class::TASK).to eq(
        'Each Asks line is N TAB a message from the human. Reply one line ' \
        'per message: N TAB R or - TAB the message cleaned: no swearing, ' \
        'speech-to-text spelling fixed, same meaning. Reply an empty text ' \
        'for a message with no content. R = an order, a spec, a rule, or a ' \
        'yes or no on a design, that must still hold after this session. ' \
        'Not R: an ack, a continue, a hold on, a question, swearing alone. ' \
        'If you are not sure, tag R. Reply nothing else.'
      )
    end
  end

  describe '.text' do
    let(:rules) { ['- A ruling has no date.'] }

    before do
      stub(Dude::Eli).rules('local') { rules }
    end

    it 'is the task words, then the eli rules, one per line' do
      expect(described_class.text).to eq(
        [described_class::TASK, *rules].join("\n")
      )
    end

    context 'when eli fails' do
      let(:rules) { ['eli: not found', '- A ruling has no date.'] }

      it 'drops the eli line' do
        expect(described_class.text).not_to include('eli: not found')
        expect(described_class.text).to end_with("\n- A ruling has no date.")
      end
    end
  end
end
