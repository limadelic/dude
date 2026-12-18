require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/selector'

describe Dude::Silo::Selector do
  let(:sut) { described_class.new(words, types) }
  let(:types) { %w[fork core] }

  context 'when a dom and a type are given' do
    let(:words) { %w[forks dom rec] }

    it 'keeps the dom' do
      expect(sut.dom).to eq('rec')
    end

    it 'keeps the type' do
      expect(sut.type).to eq('fork')
    end

    it 'is not contradictory' do
      expect(sut.contradictory?).to be false
    end
  end

  context 'when two different doms are given' do
    let(:words) { %w[dom rec dom sun] }

    it 'is contradictory' do
      expect(sut.contradictory?).to be true
    end
  end

  context 'when two different types are given' do
    let(:words) { %w[forks cores] }

    it 'is contradictory' do
      expect(sut.contradictory?).to be true
    end
  end

  context 'when a name word is given' do
    let(:words) { %w[nag] }

    it 'keeps the name in the options' do
      expect(sut.options).to eq(names: ['nag'])
    end
  end

  context 'when the dom comes with no name' do
    let(:words) { %w[dom] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when a verb comes after dom' do
    let(:words) { %w[dom on] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  %w[on off wake].each do |verb|
    context "when the word is #{verb}" do
      let(:words) { ['nag', verb] }

      it 'is a usage' do
        expect(sut.usage?).to be true
      end
    end
  end

  describe '.named?' do
    it 'matches a fork name with the word as a segment' do
      expect(described_class.named?('silo ⑂ nag', ['nag'])).to be true
    end

    it 'matches a dotted name with the word as a segment' do
      expect(described_class.named?('dude.nag', ['nag'])).to be true
    end

    it 'does not match a word that is only a prefix of a segment' do
      expect(described_class.named?('elle', ['el'])).to be false
    end

    it 'matches only when every word is a segment' do
      expect(described_class.named?('silo ⑂ nag', %w[silo el])).to be false
    end
  end
end
