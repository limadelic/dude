require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/eli'

describe Dude::Silo::Eli do
  include RR::DSL

  let(:sut) { described_class.new(argv) }
  let(:path) { '/fixture/nag/CLAUDE.local.md' }
  let(:argv) { %W[eli local #{path}] }
  let(:lines) { [] }

  before do
    stub(Dude::Eli).check(argv) { lines }
  end

  describe '#call' do
    it 'is ok when eli finds no hits' do
      expect(sut.call).to eq('ok eli')
    end

    context 'when the local has a word' do
      let(:argv) { %W[eli local gig #{path}] }

      it 'checks the local with the word' do
        expect(sut.call).to eq('ok eli')
      end
    end

    context 'when eli finds hits' do
      let(:lines) { ["#{path}:3 rule-x bad line"] }

      it 'shows the lines of eli as they are' do
        expect(sut.call).to eq("#{path}:3 rule-x bad line")
      end
    end

    context 'when eli fails' do
      let(:lines) { ['eli: bad flag'] }

      it 'is bad with the reason' do
        expect(sut.call).to eq('bad eli: bad flag')
      end
    end

    context 'when eli is not installed' do
      let(:lines) { ['eli: not found'] }

      it 'is bad as not found' do
        expect(sut.call).to eq('bad eli: not found')
      end
    end
  end
end
