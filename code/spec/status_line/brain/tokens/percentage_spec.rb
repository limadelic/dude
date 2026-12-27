require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/brain/tokens/percentage'

describe Dude::StatusLine::Brain::Tokens::Percentage do
  include RR::DSL

  let(:sut) { described_class.new(session) }
  let(:env_window) { nil }
  let(:context_window_size) { nil }
  let(:total_input_tokens) { nil }
  let(:used_percentage) { nil }

  let(:session) do
    ctx = {}
    ctx['total_input_tokens'] = total_input_tokens if total_input_tokens
    ctx['context_window_size'] = context_window_size if context_window_size
    ctx['used_percentage'] = used_percentage if used_percentage
    { 'context_window' => ctx }
  end

  before do
    stub(ENV).[] do |key|
      key == 'CLAUDE_CODE_AUTO_COMPACT_WINDOW' ? env_window : nil
    end
  end

  describe '#value with the env window of 100_000' do
    let(:env_window) { '100000' }

    context 'with a session of 200_000 and 63_650 tokens' do
      let(:context_window_size) { 200_000 }
      let(:total_input_tokens) { 63_650 }

      it('shows 95 of the threshold') { expect(sut.value).to eq(95) }
    end

    context 'with 66_999 tokens, just under the threshold' do
      let(:total_input_tokens) { 66_999 }

      it('shows 99, not 100') { expect(sut.value).to eq(99) }
    end

    context 'with 90_000 tokens, over the threshold' do
      let(:total_input_tokens) { 90_000 }

      it('caps the share at 100') { expect(sut.value).to eq(100) }
    end

    context 'with no session window size and 25_000 tokens' do
      let(:total_input_tokens) { 25_000 }

      it('takes the env window') { expect(sut.value).to eq(37) }
    end

    context 'with a session window of 80_000 and 40_000 tokens' do
      let(:env_window) { '80000' }
      let(:context_window_size) { 100_000 }
      let(:total_input_tokens) { 40_000 }

      it('takes the smallest of the three') { expect(sut.value).to eq(85) }
    end

    context 'with a session window of 100_000 and 63_650 tokens' do
      let(:env_window) { '200000' }
      let(:context_window_size) { 100_000 }
      let(:total_input_tokens) { 63_650 }

      it('takes a smaller session window') { expect(sut.value).to eq(95) }
    end

    context 'with a 300_000 env and 63_650 tokens, no session size' do
      let(:env_window) { '300000' }
      let(:total_input_tokens) { 63_650 }

      it('caps the window at 200_000') { expect(sut.value).to eq(38) }
    end

    context 'with one token and used 42' do
      let(:total_input_tokens) { 1 }
      let(:used_percentage) { 42 }

      it('shows the share, not used_percentage') { expect(sut.value).to eq(0) }
    end
  end

  describe '#value with the env window of 1' do
    let(:env_window) { '1' }
    let(:total_input_tokens) { 63_650 }
    let(:used_percentage) { 42 }

    it('clamps the negative threshold to 0') { expect(sut.value).to eq(0) }
  end

  describe '#value with the env window of 200_000' do
    let(:env_window) { '200000' }

    context 'with a session of 1_000_000 and 83_500 tokens' do
      let(:context_window_size) { 1_000_000 }
      let(:total_input_tokens) { 83_500 }

      it('shows 50 of the threshold') { expect(sut.value).to eq(50) }
    end

    context 'with no tokens and used 42' do
      let(:used_percentage) { 42 }

      it('falls back to used_percentage') { expect(sut.value).to eq(42) }
    end
  end

  describe '#value with the env window at 0' do
    let(:env_window) { '0' }
    let(:context_window_size) { 100_000 }
    let(:total_input_tokens) { 20_000 }
    let(:used_percentage) { 42 }

    it('skips env and uses used_percentage') { expect(sut.value).to eq(42) }
  end

  describe '#value without the env window' do
    context 'with a 1_000_000 session and used 42' do
      let(:context_window_size) { 1_000_000 }
      let(:total_input_tokens) { 63_650 }
      let(:used_percentage) { 42 }

      it('uses used_percentage') { expect(sut.value).to eq(42) }
    end

    context 'with no used_percentage' do
      let(:total_input_tokens) { 63_650 }

      it('shows 0 with no used_percentage') { expect(sut.value).to eq(0) }
    end
  end

  describe '#value with no context window' do
    let(:bare) { described_class.new({}) }

    it('shows 0 with no context window') { expect(bare.value).to eq(0) }
  end
end
