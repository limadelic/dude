require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/eli_argv'

describe Dude::Silo::EliArgv do
  include RR::DSL

  let(:sut) { described_class.new(roster) }
  let(:roster) { Object.new }
  let(:parentage) { Object.new }
  let(:path) { '/fixture/moth/CLAUDE.local.md' }

  before do
    stub(Dude::Silo::Parentage).new(roster) { parentage }
    stub(parentage).local_word('moth') { 'gig' }
  end

  describe '#call' do
    it 'is eli local with the word of the silo and the path' do
      expect(sut.call('moth', path)).to eq(['eli', 'local', 'gig', path])
    end

    context 'when the silo has no word' do
      before { stub(parentage).local_word('moth') { nil } }

      it 'is eli local with the path only' do
        expect(sut.call('moth', path)).to eq(['eli', 'local', path])
      end
    end
  end
end
