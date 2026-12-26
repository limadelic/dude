require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/brain/tokens/base'
require_relative '../../../../lib/dude/status_line/brain/tokens/percentage'
require 'tmpdir'

describe Dude::StatusLine::Brain::Tokens::Base do
  let(:path) { File.join(Dir.mktmpdir('log'), 'session.jsonl') }
  let(:session) { { 'transcript_path' => path } }
  let(:percentage) { Dude::StatusLine::Brain::Tokens::Percentage.new(context, '200000') }
  let(:context) do
    { 'context_window' => { 'total_input_tokens' => 124_000 } }
  end
  let(:state) { {} }
  let(:sut) { described_class.new(session.merge(context), percentage, state) }

  before do
    line = { message: { usage: { input_tokens: 50_100 } } }
    File.write(path, "#{JSON.generate(line)}\n")
  end

  describe '#tick' do
    it 'takes the base from the first request of the log' do
      expect(sut.tick).to eq(30)
    end

    it 'keeps the tokens of the base in the state' do
      sut.tick
      expect(sut.state['tokens']).to eq(50_100)
    end
  end

  describe '#peek' do
    context 'with the base in the state' do
      let(:state) { { 'tokens' => 16_700 } }

      it 'returns the base from the tokens' do
        expect(sut.peek).to eq(10)
      end
    end

    context 'with no base in the state' do
      it 'returns the current usage' do
        expect(sut.peek).to eq(74)
      end
    end
  end

  describe 'the base before the first request after a compact' do
    let(:context) { { 'context_window' => { 'total_input_tokens' => 41_750 } } }
    let(:compact) {
      "#{JSON.generate(type: 'system', subtype: 'compact_boundary')}\n"
    }

    before { File.write(path, compact) }

    it 'keeps the lowest percentage seen' do
      first = sut.tick
      expect([first, later_tick(71_810, sut.state)]).to eq([25, 25])
    end

    it 'starts again at a new compact' do
      sut.tick
      File.write(path, compact, mode: 'a')
      expect(later_tick(66_800, sut.state)).to eq(40)
    end

    def later_tick(tokens, state)
      s = session.merge('context_window' => { 'total_input_tokens' => tokens })
      described_class.new(
        s,
        Dude::StatusLine::Brain::Tokens::Percentage.new(s, '200000'), state
      ).tick
    end
  end
end
