require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/selector'

describe Dude::Silo::Selector do
  let(:sut) { described_class.new(words, types, known) }
  let(:types) { %w[core idol] }
  let(:known) { %w[nags loops] }

  context 'when a dom and a type are given' do
    let(:words) { %w[forks dom rec] }

    it 'keeps the dom' do
      expect(sut.dom).to eq('rec')
    end

    it 'keeps the type' do
      expect(sut.forks?).to be true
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
    let(:words) { %w[cores idols] }

    it 'is contradictory' do
      expect(sut.contradictory?).to be true
    end
  end

  context 'when forks are given with a type' do
    let(:words) { %w[forks cores] }

    it 'keeps the type' do
      expect(sut.type).to eq('core')
    end

    it 'keeps the forks filter' do
      expect(sut.forks?).to be true
    end

    it 'is not contradictory' do
      expect(sut.contradictory?).to be false
    end
  end

  context 'when a silo is given by its exact name' do
    let(:words) { %w[silo nag] }

    it 'keeps the name in the options' do
      expect(sut.options).to eq(silos: ['nag'])
    end
  end

  context 'when a glob follows a plural' do
    let(:words) { %w[silos *kent] }

    it 'keeps the glob in the options' do
      expect(sut.options).to eq(globs: ['*kent'])
    end
  end

  context 'when a glob follows a type' do
    let(:words) { %w[dom rec forks *kent*] }

    it 'keeps the glob and the dom' do
      expect(sut.options).to eq(dom: 'rec', globs: ['*kent*'])
    end
  end

  context 'when a glob follows a type after a dom' do
    let(:words) { %w[dom rec forks *kent] }

    it 'is not a usage' do
      expect(sut.usage?).to be false
    end

    it 'keeps the glob and the dom' do
      expect(sut.options).to eq(dom: 'rec', globs: ['*kent'])
    end

    it 'keeps the type' do
      expect(sut.forks?).to be true
    end
  end

  context 'when a glob comes before the plural' do
    let(:words) { %w[*kent silos] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when a glob comes right after silos and a type follows it' do
    let(:words) { %w[silos nag* forks] }

    it 'keeps the glob and the type' do
      expect(sut.options).to eq(globs: ['nag*'])
      expect(sut.forks?).to be true
    end
  end

  context 'when a glob comes after a word that is not a plural' do
    let(:words) { %w[silos dom rec *kent] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when a bare word is given' do
    let(:words) { %w[silos nag] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when a verb word follows a plural' do
    let(:words) { %w[silos sort] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when a word without a star follows a type' do
    let(:words) { %w[forks nag] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when a glob comes with no plural' do
    let(:words) { %w[dom rec *kent] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when the silo has no name' do
    let(:words) { %w[silo] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when the filters come in another order' do
    let(:words) { %w[silo nag dom rec] }
    let(:other) { described_class.new(%w[dom rec silo nag], types, known) }

    it 'keeps the same options' do
      expect(sut.options).to eq(other.options)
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
      let(:words) { ['silos', verb] }

      it 'is a usage' do
        expect(sut.usage?).to be true
      end
    end
  end

  context 'when an idol role follows forks' do
    let(:words) { %w[forks idol kent] }

    it 'keeps the idol type' do
      expect(sut.type).to eq('idol')
    end

    it 'keeps the forks filter' do
      expect(sut.forks?).to be true
    end

    it 'keeps the role as the name' do
      expect(sut.options).to eq(named: 'kent')
    end

    it 'is not a usage' do
      expect(sut.usage?).to be false
    end
  end

  context 'when an idol role comes before forks' do
    let(:words) { %w[idol kent forks] }

    it 'keeps the forks filter' do
      expect(sut.forks?).to be true
    end

    it 'keeps the role as the name' do
      expect(sut.options).to eq(named: 'kent')
    end
  end

  %w[core solo].each do |type|
    context "when a #{type} name follows forks" do
      let(:words) { ['forks', type, 'oak'] }

      it 'keeps the type and the name' do
        expect(sut.options).to eq(named: 'oak')
        expect(sut.type).to eq(type)
      end

      it 'keeps the forks filter' do
        expect(sut.forks?).to be true
      end

      it 'checks the name for its type' do
        expect(sut.checks).to eq([[type, 'oak']])
      end
    end

    context "when a #{type} name comes before forks" do
      let(:words) { [type, 'oak', 'forks'] }
      let(:other) { described_class.new(['forks', type, 'oak'], types, known) }

      it 'keeps the same options as the other order' do
        expect(sut.options).to eq(other.options)
      end

      it 'is not a usage' do
        expect(sut.usage?).to be false
      end
    end

    context "when the #{type} has no name" do
      let(:words) { ['forks', type] }

      it 'is a usage' do
        expect(sut.usage?).to be true
      end
    end
  end

  context 'when a solo name follows dom' do
    let(:words) { %w[dom moss solo fern] }

    it 'keeps the dom and the name' do
      expect(sut.options).to eq(dom: 'moss', named: 'fern')
    end
  end

  context 'when two names of different types are given' do
    let(:words) { %w[core oak solo fern] }

    it 'is contradictory' do
      expect(sut.contradictory?).to be true
    end
  end

  context 'when a fork name follows a plural' do
    let(:words) { ['silos', 'fork', 'oak ⑂ sprout'] }

    it 'keeps the fork name as the silo' do
      expect(sut.options).to eq(silos: ['oak ⑂ sprout'])
    end

    it 'keeps the forks filter' do
      expect(sut.forks?).to be true
    end

    it 'checks the fork name' do
      expect(sut.checks).to eq([['fork', 'oak ⑂ sprout']])
    end

    it 'is not a usage' do
      expect(sut.usage?).to be false
    end
  end

  context 'when a fork name comes after dom' do
    let(:words) { %w[dom oak fork sprout] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when the fork has no name' do
    let(:words) { %w[silos fork] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when the fork is followed by a verb' do
    let(:words) { %w[silos fork on] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when the idol has no name' do
    let(:words) { %w[forks idol] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when the idol is followed by a verb' do
    let(:words) { %w[forks idol on] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when a don follows nags' do
    let(:words) { %w[nags don rec] }

    it 'keeps the don dom' do
      expect(sut.dons).to eq(['rec'])
    end

    it 'keeps the nags filter' do
      expect(sut.filters).to eq(['nags'])
    end

    it 'is not a usage' do
      expect(sut.usage?).to be false
    end
  end

  context 'when a don comes before nags' do
    let(:words) { %w[don rec nags] }
    let(:other) { described_class.new(%w[nags don rec], types, known) }

    it 'keeps the same options' do
      expect(sut.options).to eq(other.options)
    end
  end

  context 'when the don has no name' do
    let(:words) { %w[nags don] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when a verb comes after don' do
    let(:words) { %w[don on] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end

  context 'when nags follows a dom' do
    let(:words) { %w[dom rec nags] }

    it 'keeps the nags filter and the dom' do
      expect(sut.filters).to eq(['nags'])
      expect(sut.dom).to eq('rec')
    end
  end

  context 'when nags comes before the dom' do
    let(:words) { %w[nags dom rec] }
    let(:other) { described_class.new(%w[dom rec nags], types, known) }

    it 'keeps the same options' do
      expect(sut.options).to eq(other.options)
    end

    it 'keeps the nags filter' do
      expect(sut.filters).to eq(['nags'])
    end

    it 'gives the same filters' do
      expect(sut.filters).to eq(other.filters)
    end

    it 'keeps the dom' do
      expect(sut.dom).to eq('rec')
    end

    it 'gives the same dom' do
      expect(sut.dom).to eq(other.dom)
    end
  end

  context 'when both filters are given' do
    let(:words) { %w[nags dom rec loops] }

    it 'keeps both filters in the order given' do
      expect(sut.filters).to eq(%w[nags loops])
    end
  end

  context 'when loops follows silos' do
    let(:words) { %w[silos loops] }

    it 'is not a usage' do
      expect(sut.usage?).to be false
    end

    it 'keeps the loops filter' do
      expect(sut.filters).to eq(['loops'])
    end
  end

  context 'when a minus type is given' do
    let(:words) { %w[-idols] }

    it 'keeps the type in a minus filter' do
      expect(sut.minus.map(&:type)).to eq(['idol'])
    end

    it 'keeps no plain type' do
      expect(sut.type).to be_nil
    end
  end

  context 'when a minus forks filter follows silos' do
    let(:words) { %w[silos -forks] }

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

  context 'when a minus name follows a plain type word' do
    let(:words) { %w[-idol kent] }

    it 'keeps the type and the name in the minus filter' do
      expect(sut.minus.map(&:options)).to eq([{ named: 'kent' }])
      expect(sut.minus.map(&:type)).to eq(['idol'])
    end

    it 'is not a usage' do
      expect(sut.usage?).to be false
    end
  end

  context 'when a minus glob follows silos' do
    let(:words) { %w[silos -*finch*] }

    it 'keeps the glob in a minus filter' do
      expect(sut.minus.map(&:options)).to eq([{ globs: ['*finch*'] }])
    end

    it 'keeps no plain glob' do
      expect(sut.globs).to be_empty
    end
  end

  context 'when a plain word follows a minus word' do
    let(:words) { %w[silos -forks dom rec] }

    it 'keeps the dom as a plain filter' do
      expect(sut.dom).to eq('rec')
    end

    it 'keeps the forks in the minus filter' do
      expect(sut.minus.map(&:forks?)).to eq([true])
    end
  end

  context 'when a fork name ends at a minus word' do
    let(:words) { %w[silos fork oak -forks dom rec] }

    it 'keeps the fork name as the silo' do
      expect(sut.silos).to eq(['oak'])
    end

    it 'keeps the dom after the minus word' do
      expect(sut.dom).to eq('rec')
    end
  end

  context 'when two minus words are given' do
    let(:words) { %w[-idols -forks] }

    it 'keeps both minus filters' do
      expect(sut.minus.size).to eq(2)
    end
  end

  context 'when a minus word is not a filter' do
    let(:words) { %w[silos -gecko] }

    it 'keeps the word as unknown' do
      expect(sut.unknown).to eq('-gecko')
    end

    it 'keeps no minus filter' do
      expect(sut.minus).to be_empty
    end
  end

  context 'when the minus word is rm' do
    let(:words) { %w[silos -rm] }

    it 'keeps the word as unknown' do
      expect(sut.unknown).to eq('-rm')
    end
  end

  context 'when the minus word has no name' do
    let(:words) { %w[silos -dom] }

    it 'keeps the word as unknown' do
      expect(sut.unknown).to eq('-dom')
    end
  end

  context 'when a word follows the filters' do
    let(:words) { %w[silos nags bogus] }

    it 'is a usage' do
      expect(sut.usage?).to be true
    end
  end
end
