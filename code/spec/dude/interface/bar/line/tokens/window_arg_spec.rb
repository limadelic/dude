require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/interface/bar/line/' \
                 'tokens/percentage'

module Dude
  module Interface
    describe Bar::Line::Tokens::Percentage, 'window argument' do
      let(:session) do
        { 'context_window' => { 'total_input_tokens' => 63_650 } }
      end
      let(:argued) { described_class.new(session, '100000') }
      let(:unset) { described_class.new(session, nil) }

      context 'when the argument sets a window' do
        it('takes the argument window') { expect(argued.value).to eq(95) }
      end

      context 'when no window is set' do
        it('takes the default window') { expect(unset.of(100_000)).to eq(50) }
      end
    end
  end
end
