require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/brain/tokens/percentage'

describe Dude::StatusLine::Brain::Tokens::Percentage, 'window argument' do
  include RR::DSL

  let(:session) { { 'context_window' => { 'total_input_tokens' => 63_650 } } }
  let(:env) { nil }
  let(:argued) { described_class.new(session, '100000') }
  let(:implicit) { described_class.new(session) }

  before { stub(ENV).[]('CLAUDE_CODE_AUTO_COMPACT_WINDOW') { env } }

  context 'when the environment sets a window' do
    let(:env) { '1' }

    it('takes the argument window') { expect(argued.value).to eq(95) }
  end

  context 'when the argument is left out' do
    let(:env) { '100000' }

    it('takes the environment window') { expect(implicit.value).to eq(95) }
  end

  context 'when no window is set' do
    it('takes the default window') { expect(implicit.of(100_000)).to eq(50) }
  end
end
