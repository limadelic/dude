require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/selector'
require_relative '../../../../lib/dude/grammar/sentence'

describe Dude::Dudes::Lists::Selector do
  let(:sut) { described_class.new(terms) }
  let(:terms) { Dude::Grammar::Sentence.new(filters.join(' ').split).terms }

  context 'when a dom and forks are given' do
    let(:filters) { ['dom rec', 'forks'] }

    it 'keeps the dom' do
      expect(sut.dom).to eq('rec')
    end

    it 'keeps the forks filter' do
      expect(sut.forks?).to be true
    end

    it 'is not contradictory' do
      expect(sut.contradictory?).to be false
    end
  end

  context 'when two different doms are given' do
    let(:filters) { ['dom rec', 'dom sun'] }

    it 'is contradictory' do
      expect(sut.contradictory?).to be true
    end
  end

  context 'when two different types are given' do
    let(:filters) { %w[cores idols] }

    it 'is contradictory' do
      expect(sut.contradictory?).to be true
    end
  end

  context 'when forks are given with a type' do
    let(:filters) { %w[forks cores] }

    it 'keeps the type' do
      expect(sut.type).to eq('core')
    end

    it 'keeps the forks filter' do
      expect(sut.forks?).to be true
    end
  end

  context 'when a dude is given by its exact name' do
    let(:filters) { ['@ nag'] }

    it 'keeps the name in the options' do
      expect(sut.options).to eq(dudes: ['nag'])
    end
  end

  context 'when a glob is given alone' do
    let(:filters) { %w[*kent] }

    it 'keeps the glob in the options' do
      expect(sut.options).to eq(globs: ['*kent'])
    end
  end

  context 'when a glob comes with a dom and forks' do
    let(:filters) { ['dom rec', 'forks', '*kent*'] }

    it 'keeps the glob and the dom' do
      expect(sut.options).to eq(dom: 'rec', fork_globs: ['*kent*'])
    end
  end

  context 'when a glob comes before the plural' do
    let(:filters) { %w[*kent ls] }

    it 'keeps the glob in the options' do
      expect(sut.options).to eq(globs: ['*kent'])
    end
  end

  context 'when a glob with a star in the middle follows ls' do
    let(:filters) { ['ls', 'nag*', 'forks'] }

    it 'keeps the glob as a fork glob' do
      expect(sut.options).to eq(fork_globs: ['nag*'])
    end

    it 'keeps the forks filter' do
      expect(sut.forks?).to be true
    end
  end

  context 'when a glob comes before forks' do
    let(:filters) { %w[fe* forks] }

    it 'keeps the glob as a fork glob' do
      expect(sut.options).to eq(fork_globs: ['fe*'])
    end
  end

  context 'when a fork glob is given' do
    let(:filters) { %w[forks fe*] }

    it 'is filtered' do
      expect(sut.filtered?).to be true
    end
  end

  context 'when a glob is taken out of forks' do
    let(:filters) { %w[forks -fe*] }

    it 'keeps the glob as a fork glob in the minus filter' do
      expect(sut.minus.map(&:options)).to eq([{ fork_globs: ['fe*'] }])
    end

    it 'keeps no plain glob' do
      expect(sut.globs).to be_empty
    end
  end

  context 'when a glob is taken out before forks' do
    let(:filters) { %w[-fe* forks] }

    it 'keeps the glob as a fork glob in the minus filter' do
      expect(sut.minus.map(&:options)).to eq([{ fork_globs: ['fe*'] }])
    end
  end

  context 'when forks is taken out of a glob' do
    let(:filters) { %w[-forks fe*] }

    it 'keeps the glob as a whole name glob' do
      expect(sut.options).to eq(globs: ['fe*'])
    end
  end

  context 'when a glob comes with ls and no forks' do
    let(:filters) { %w[ls fe*] }

    it 'keeps the glob as a whole name glob' do
      expect(sut.options).to eq(globs: ['fe*'])
    end
  end

  context 'when the filters come in another order' do
    let(:filters) { ['@ nag', 'dom rec'] }
    let(:other) { described_class.new(Dude::Grammar::Sentence.new(%w[dom rec @ nag]).terms) }

    it 'keeps the same options' do
      expect(sut.options).to eq(other.options)
    end
  end

  context 'when an idol role follows forks' do
    let(:filters) { ['forks', 'idol kent'] }

    it 'keeps the idol type' do
      expect(sut.type).to eq('idol')
    end

    it 'keeps the forks filter' do
      expect(sut.forks?).to be true
    end

    it 'keeps the role as the name' do
      expect(sut.options).to eq(named: 'kent')
    end
  end

  context 'when the idols filter is given' do
    let(:filters) { %w[idols] }

    it 'keeps the idol type' do
      expect(sut.type).to eq('idol')
    end
  end

  %w[core solo].each do |type|
    context "when a #{type} name follows forks" do
      let(:filters) { ['forks', "#{type} oak"] }

      it 'keeps the type and the name' do
        expect(sut.options).to eq(named: 'oak')
        expect(sut.type).to eq(type)
      end

      it 'checks the name for its type' do
        expect(sut.checks).to eq([[type, 'oak']])
      end
    end
  end

  context 'when a solo name follows dom' do
    let(:filters) { ['dom moss', 'solo fern'] }

    it 'keeps the dom and the name' do
      expect(sut.options).to eq(dom: 'moss', named: 'fern')
    end
  end

  context 'when two names of different types are given' do
    let(:filters) { ['core oak', 'solo fern'] }

    it 'is contradictory' do
      expect(sut.contradictory?).to be true
    end
  end

  context 'when a fork name is followed by a fork glob' do
    let(:filters) { %w[fork feat fe*] }

    it 'keeps the glob as a fork glob and the name as a group' do
      expect(sut.options).to eq(groups: ['feat'], fork_globs: ['fe*'])
    end

    it 'keeps no plain glob' do
      expect(sut.globs).to be_empty
    end
  end

  context 'when a fork name follows a plural' do
    let(:filters) { ['ls', 'fork oak ⑂ sprout'] }

    it 'keeps the fork name as the group' do
      expect(sut.options).to eq(groups: ['oak ⑂ sprout'])
    end

    it 'keeps the forks filter' do
      expect(sut.forks?).to be true
    end

    it 'checks the fork name' do
      expect(sut.checks).to eq([['fork', 'oak ⑂ sprout']])
    end
  end

  context 'when a fork name follows dom' do
    let(:filters) { ['dom oak', 'fork sprout'] }

    it 'keeps the dom and the fork name as the group' do
      expect(sut.options).to eq(dom: 'oak', groups: ['sprout'])
    end

    it 'is filtered' do
      expect(sut.filtered?).to be true
    end
  end

  context 'when a fork name comes before dom' do
    let(:filters) { ['fork sprout', 'dom oak'] }

    it 'keeps the dom and the fork name as the group' do
      expect(sut.options).to eq(dom: 'oak', groups: ['sprout'])
    end
  end

  context 'when a fork glob follows dom' do
    let(:filters) { ['dom oak', 'fork sp*'] }

    it 'keeps the glob as the group' do
      expect(sut.options).to eq(dom: 'oak', groups: ['sp*'])
    end
  end

  context 'when two fork names are given' do
    let(:filters) { ['fork dew', 'fork mist'] }

    it 'keeps both names as groups' do
      expect(sut.options).to eq(groups: %w[dew mist])
    end
  end

  context 'when a fork name is taken out' do
    let(:filters) { ['ls', '-fork dew'] }

    it 'keeps the fork name in a minus filter' do
      expect(sut.minus.map(&:options)).to eq([{ groups: ['dew'] }])
    end

    it 'keeps no plain group' do
      expect(sut.groups).to be_empty
    end
  end

  context 'when a don follows nags' do
    let(:filters) { ['nags', 'don rec'] }

    it 'keeps the don dom' do
      expect(sut.dons).to eq(['rec'])
    end

    it 'keeps the nags filter' do
      expect(sut.filters).to eq(['nags'])
    end
  end

  context 'when nags follows a dom' do
    let(:filters) { ['dom rec', 'nags'] }

    it 'keeps the nags filter and the dom' do
      expect(sut.filters).to eq(['nags'])
      expect(sut.dom).to eq('rec')
    end
  end

  context 'when both filters are given' do
    let(:filters) { ['nags', 'dom rec', 'loops'] }

    it 'keeps both filters in the order given' do
      expect(sut.filters).to eq(%w[nags loops])
    end
  end

  context 'when a minus type is given' do
    let(:filters) { ['-idols'] }

    it 'keeps the type in a minus filter' do
      expect(sut.minus.map(&:type)).to eq(['idol'])
    end

    it 'keeps no plain type' do
      expect(sut.type).to be_nil
    end
  end

  context 'when a minus forks filter follows ls' do
    let(:filters) { ['ls', '-forks'] }

    it 'keeps the forks in a minus filter' do
      expect(sut.minus.map(&:forks?)).to eq([true])
    end

    it 'keeps no plain forks filter' do
      expect(sut.forks?).to be false
    end

    it 'is filtered' do
      expect(sut.filtered?).to be true
    end
  end

  context 'when a minus name is given' do
    let(:filters) { ['-idol kent'] }

    it 'keeps the type and the name in the minus filter' do
      expect(sut.minus.map(&:options)).to eq([{ named: 'kent' }])
      expect(sut.minus.map(&:type)).to eq(['idol'])
    end
  end

  context 'when a minus glob follows ls' do
    let(:filters) { ['ls', '-*finch*'] }

    it 'keeps the glob in a minus filter' do
      expect(sut.minus.map(&:options)).to eq([{ globs: ['*finch*'] }])
    end

    it 'keeps no plain glob' do
      expect(sut.globs).to be_empty
    end
  end

  context 'when a plain filter follows a minus filter' do
    let(:filters) { ['ls', '-forks', 'dom rec'] }

    it 'keeps the dom as a plain filter' do
      expect(sut.dom).to eq('rec')
    end

    it 'keeps the forks in the minus filter' do
      expect(sut.minus.map(&:forks?)).to eq([true])
    end
  end

  context 'when a fork name is followed by a minus filter' do
    let(:filters) { ['ls', 'fork oak', '-forks', 'dom rec'] }

    it 'keeps the fork name as the group' do
      expect(sut.groups).to eq(['oak'])
    end

    it 'keeps the dom after the minus filter' do
      expect(sut.dom).to eq('rec')
    end
  end

  context 'when two minus filters are given' do
    let(:filters) { ['-idols', '-forks'] }

    it 'keeps both minus filters' do
      expect(sut.minus.size).to eq(2)
    end
  end

  context 'when color is a filter' do
    let(:filters) { %w[idols color] }

    it 'keeps the color in the filters' do
      expect(sut.filters).to eq(['color'])
    end
  end

  context 'when color is taken out of the filters' do
    let(:filters) { %w[ls -color] }

    it 'keeps the color in a minus filter' do
      expect(sut.minus.map(&:filters)).to eq([['color']])
    end
  end
end
