require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/dons'
require_relative '../../../lib/dude/silo/keep'
require_relative '../../../lib/dude/silo/predicates'

describe Dude::Silo::Predicates do
  let(:sut) { described_class.new(roster, Dude::Silo::Dons.new(Object.new)) }
  let(:roster) do
    {
      'pine.kent' => { 'dom' => 'pine', 'type' => 'idol' },
      'pine.dash' => { 'dom' => 'pine', 'type' => 'core' },
      'oak' => { 'dom' => 'oak', 'type' => 'core' },
      'oak ⑂ sprout' => { 'dom' => 'oak', 'parent' => 'oak' },
      'pine.kent ⑂ live' => { 'dom' => 'pine', 'parent' => 'pine.kent' }
    }
  end
  let(:type) { nil }
  let(:forks) { false }
  let(:dom) { nil }
  let(:silos) { [] }
  let(:globs) { [] }
  let(:sets) { [] }
  let(:named) { nil }
  let(:kept) do
    Dude::Silo::Keep.new(
      sut.call(
        type: type, forks: forks, dom: dom, silos: silos, globs: globs,
        sets: sets, named: named
      )
    )
  end

  describe '#call' do
    context 'with a type' do
      let(:type) { 'idol' }

      it 'keeps a row of the type' do
        expect(kept.call('pine.kent', 'pine')).to be true
      end

      it 'leaves out a row of another type' do
        expect(kept.call('oak', 'oak')).to be false
      end
    end

    context 'with forks' do
      let(:forks) { true }

      it 'keeps a fork' do
        expect(kept.call('oak ⑂ sprout', 'oak')).to be true
      end

      it 'leaves out a silo that is not a fork' do
        expect(kept.call('oak', 'oak')).to be false
      end
    end

    context 'with a silo or fork name' do
      let(:silos) { ['oak ⑂ sprout'] }

      it 'keeps the row with that name' do
        expect(kept.call('oak ⑂ sprout', 'oak')).to be true
      end

      it 'leaves out a row with another name' do
        expect(kept.call('pine.dash', 'pine')).to be false
      end
    end

    context 'with a name and no forks' do
      let(:named) { 'kent' }

      it 'keeps the silo the name names' do
        expect(kept.call('pine.kent', 'pine')).to be true
      end

      it 'leaves out a fork of that silo' do
        expect(kept.call('pine.kent ⑂ live', 'pine')).to be false
      end
    end

    context 'with a name and forks' do
      let(:named) { 'kent' }
      let(:forks) { true }

      it 'keeps a fork of that silo' do
        expect(kept.call('pine.kent ⑂ live', 'pine')).to be true
      end

      it 'leaves out the silo itself' do
        expect(kept.call('pine.kent', 'pine')).to be false
      end
    end

    context 'with a dom' do
      let(:dom) { 'pine' }

      it 'keeps a row of that dom' do
        expect(kept.call('pine.dash', 'pine')).to be true
      end

      it 'leaves out a row of another dom' do
        expect(kept.call('oak', 'oak')).to be false
      end
    end

    context 'with a glob' do
      let(:globs) { ['pine*'] }

      it 'keeps a row the glob matches' do
        expect(kept.call('pine.dash', 'pine')).to be true
      end

      it 'leaves out a row the glob does not match' do
        expect(kept.call('oak', 'oak')).to be false
      end
    end

    context 'with a set' do
      let(:sets) { [['pine.dash']] }

      it 'keeps a row in the set' do
        expect(kept.call('pine.dash', 'pine')).to be true
      end

      it 'leaves out a row outside the set' do
        expect(kept.call('oak', 'oak')).to be false
      end
    end
  end

  describe '#of_live' do
    let(:rows) { [{ 'name' => 'pine.kent ⑂ live' }] }
    let(:live) { Dude::Silo::Keep.new([sut.of_live(rows)]) }

    it 'keeps a core silo that is not live' do
      expect(live.call('oak', 'oak')).to be true
    end

    it 'keeps a fork that is live' do
      expect(live.call('pine.kent ⑂ live', 'pine')).to be true
    end

    it 'leaves out a fork that is not live' do
      expect(live.call('oak ⑂ sprout', 'oak')).to be false
    end
  end
end
