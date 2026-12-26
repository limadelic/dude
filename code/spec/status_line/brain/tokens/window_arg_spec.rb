require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/brain/tokens/percentage'

describe Dude::StatusLine::Brain::Tokens::Percentage, 'window argument' do
  include RR::DSL

  let(:session) { { 'context_window' => { 'total_input_tokens' => 63_650 } } }

  it 'takes the window from the argument over the environment' do
    stub(ENV).[] { |key| key == 'CLAUDE_CODE_AUTO_COMPACT_WINDOW' ? '1' : nil }
    expect(described_class.new(session, '100000').value).to eq(95)
  end

  it 'takes the window from the environment when no argument is given' do
    stub(ENV).[] do |key|
      key == 'CLAUDE_CODE_AUTO_COMPACT_WINDOW' ? '100000' : nil
    end
    expect(described_class.new(session).value).to eq(95)
  end
end
