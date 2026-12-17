require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/prompt'

describe Dude::Local::Prompt do
  include RR::DSL

  describe '.text' do
    let(:rules) { ['- no swearing', '- At most one RILEY line'] }

    before do
      stub(Dude::Eli).rules('local') { rules }
    end

    it 'is the task words, then the eli rules, one per line' do
      expect(described_class.text).to eq(
        [described_class::TASK, *rules].join("\n")
      )
    end
  end
end
