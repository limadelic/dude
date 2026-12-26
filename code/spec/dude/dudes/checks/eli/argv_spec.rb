require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/checks/eli_argv'

describe Dude::Dudes::Checks::EliArgv do
  include RR::DSL

  let(:sut) { described_class.new(roster) }
  let(:roster) { Object.new }
  let(:parentage) { Object.new }
  let(:path) { '/fixture/moth/CLAUDE.local.md' }

  before do
    stub(Dude::Dudes::Parentage).new(roster) { parentage }
    stub(parentage).local_word('moth') { 'gig' }
  end

  describe '#call' do
    it 'is local with the word of the dude and the path' do
      expect(sut.call('moth', path)).to eq(['local', 'gig', path])
    end

    context 'when the dude has no word' do
      before { stub(parentage).local_word('moth') { nil } }

      it 'is local with the path only' do
        expect(sut.call('moth', path)).to eq(['local', path])
      end
    end
  end
end
