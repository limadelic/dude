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

    it 'holds the key words' do
      expect(described_class::TASK).to include(
        'Use an existing key of the Local when the ruling is on that topic, ' \
        'so that it replaces that line. Keep the meaning of the new ruling, ' \
        'and keep the old meaning only when the new one does not replace it.'
      )
    end

    it 'holds the RILEY words' do
      expect(described_class::TASK).to include(
        'RILEY N when message N names the one main thing to work on. ' \
        'RILEY+ N when it adds to the current riley. At most one RILEY line.'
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
