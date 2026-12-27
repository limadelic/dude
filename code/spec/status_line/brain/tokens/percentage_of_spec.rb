require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/brain/tokens/percentage'

describe Dude::StatusLine::Brain::Tokens::Percentage do
  let(:session) { { 'context_window' => { 'context_window_size' => 200_000 } } }

  describe '#of with compact window' do
    let(:sut) { described_class.new(session, '200000') }

    it 'takes the share of the autocompact threshold' do
      expect(sut.of(83_500)).to eq(50)
    end

    it 'takes zero tokens as zero' do
      expect(sut.of(0)).to eq(0)
    end
  end

  describe '#of without compact window' do
    let(:sut) { described_class.new(session, '0') }
    let(:zero_size) { { 'context_window' => { 'context_window_size' => 0 } } }
    let(:zero) { described_class.new(zero_size, '0') }

    it 'takes the share of the session window' do
      expect(sut.of(86_000)).to eq(43)
    end

    it 'rounds the share like the used percentage' do
      expect(sut.of(65_200)).to eq(33)
    end

    it('takes the default for zero') { expect(zero.of(50_000)).to eq(25) }
  end
end
