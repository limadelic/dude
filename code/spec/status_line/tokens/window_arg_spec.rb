require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/tokens/percentage'

describe Dude::StatusLine::Tokens::Percentage, 'window argument' do
  let(:session) { { 'context_window' => { 'total_input_tokens' => 63_650 } } }
  let(:argued) { described_class.new(session, '100000') }
  let(:unset) { described_class.new(session, nil) }

  context 'when the argument sets a window' do
    it('takes the argument window') { expect(argued.value).to eq(95) }
  end

  context 'when no window is set' do
    it('takes the default window') { expect(unset.of(100_000)).to eq(50) }
  end
end
