require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/eli'

describe Dude::Silo::Eli do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/fixture/nag/CLAUDE.local.md' }
  let(:lines) { [] }

  before do
    stub(Dude::Eli).check('local', path) { lines }
  end

  describe '#call' do
    it 'is ok when eli finds no hits' do
      expect(sut.call).to eq('ok eli')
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

  describe '#hits' do
    let(:lines) { ["#{path}:3 rule-x bad line"] }

    it 'is the lines of eli when it finds hits' do
      expect(sut.hits).to eq(lines)
    end

    context 'when eli fails' do
      let(:lines) { ['eli: bad flag'] }

      it 'has no hits' do
        expect(sut.hits).to eq([])
      end
    end

    context 'when eli is not installed' do
      let(:lines) { ['eli: not found'] }

      it 'has no hits' do
        expect(sut.hits).to eq([])
      end
    end
  end

  describe 'one check' do
    let(:lines) { ["#{path}:3 rule-x bad line"] }

    it 'runs eli once for the call and the hits' do
      calls = 0
      stub(Dude::Eli).check('local', path) { calls += 1; lines }
      sut.call
      sut.hits
      expect(calls).to eq(1)
    end
  end

  describe '.rules' do
    let(:lines) { ['- dude local: words'] }

    before do
      stub(Dude::Eli).rules('local') { lines }
    end

    it 'prints the rules of eli as they are' do
      expect(described_class.rules).to eq('- dude local: words')
    end

    context 'when eli fails' do
      let(:lines) { ['eli: bad flag'] }

      it 'is bad with the reason' do
        expect(described_class.rules).to eq('bad eli: bad flag')
      end
    end

    context 'when eli is not installed' do
      let(:lines) { ['eli: not found'] }

      it 'is bad as not found' do
        expect(described_class.rules).to eq('bad eli: not found')
      end
    end
  end
end
