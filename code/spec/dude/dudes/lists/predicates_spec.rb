require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/dons'
require_relative '../../../../lib/dude/dudes/lists/keep'
require_relative '../../../../lib/dude/dudes/lists/predicates'

describe Dude::Dudes::Lists::Predicates do
  let(:parentage) { Dude::Dudes::Parentage.new(roster) }
  let(:dons) { Dude::Dudes::Lists::Dons.new(Object.new, Dude::Dudes::Sleep::Parked.new, parentage) }
  let(:sut) { described_class.new(roster, dons, parentage) }
  let(:roster) do
    {
      'pine.kent' => { 'dom' => 'pine', 'type' => 'idol' },
      'pine.dash' => { 'dom' => 'pine', 'type' => 'core' },
      'oak' => { 'dom' => 'oak', 'type' => 'core' },
      'oak ⑂ sprout' => {
        'dom' => 'oak', 'parent' => 'oak', 'fork' => 'sprout'
      },
      'pine.kent ⑂ live' => {
        'dom' => 'pine', 'parent' => 'pine.kent', 'fork' => 'live'
      }
    }
  end
  let(:type) { nil }
  let(:forks) { false }
  let(:dom) { nil }
  let(:dudes) { [] }
  let(:globs) { [] }
  let(:fork_globs) { [] }
  let(:sets) { [] }
  let(:named) { nil }
  let(:groups) { [] }
  let(:fig_roster) do
    {
      'otter ⑂ feat' => {
        'dom' => 'fig', 'parent' => 'otter', 'fork' => 'feat'
      },
      'crow' => { 'dom' => 'plum', 'type' => 'core' },
      'crow ⑂ feat' => {
        'dom' => 'fig ⑂ feat', 'parent' => 'crow', 'fork' => 'feat'
      },
      'reed ⑂ feat' => {
        'dom' => 'fig ⑂ bolt', 'parent' => 'reed', 'fork' => 'feat'
      },
      'figs ⑂ feat' => {
        'dom' => 'figs ⑂ feat', 'parent' => 'figs', 'fork' => 'feat'
      }
    }
  end
  let(:kept) do
    Dude::Dudes::Lists::Keep.new(
      sut.call(
        type: type, forks: forks, dom: dom, dudes: dudes, globs: globs,
        fork_globs: fork_globs, sets: sets, named: named, groups: groups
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

      it 'leaves out a dude that is not a fork' do
        expect(kept.call('oak', 'oak')).to be false
      end
    end

    context 'with a dude or fork name' do
      let(:dudes) { ['oak ⑂ sprout'] }

      it 'keeps the row with that name' do
        expect(kept.call('oak ⑂ sprout', 'oak')).to be true
      end

      it 'leaves out a row with another name' do
        expect(kept.call('pine.dash', 'pine')).to be false
      end
    end

    context 'with a name and no forks' do
      let(:named) { 'kent' }

      it 'keeps the dude the name names' do
        expect(kept.call('pine.kent', 'pine')).to be true
      end

      it 'leaves out a fork of that dude' do
        expect(kept.call('pine.kent ⑂ live', 'pine')).to be false
      end
    end

    context 'with a name and forks' do
      let(:named) { 'kent' }
      let(:forks) { true }

      it 'keeps a fork of that dude' do
        expect(kept.call('pine.kent ⑂ live', 'pine')).to be true
      end

      it 'leaves out the dude itself' do
        expect(kept.call('pine.kent', 'pine')).to be false
      end
    end

    context 'with a fork suffix as a group' do
      let(:groups) { ['sprout'] }

      it 'keeps a fork with that suffix' do
        expect(kept.call('oak ⑂ sprout', 'oak')).to be true
      end

      it 'leaves out a fork with another suffix' do
        expect(kept.call('pine.moss ⑂ live', 'pine')).to be false
      end
    end

    context 'with two fork suffixes as groups' do
      let(:groups) { %w[sprout live] }
      let(:roster) do
        super().merge(
          'pine.moss ⑂ live' => {
            'dom' => 'pine', 'parent' => 'pine.moss', 'fork' => 'live'
          }
        )
      end

      it 'keeps a fork with either suffix' do
        expect(kept.call('pine.moss ⑂ live', 'pine')).to be true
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

    context 'with two globs' do
      let(:globs) { ['pine*', '*dash'] }

      it 'keeps a row both match' do
        expect(kept.call('pine.dash', 'pine')).to be true
      end

      it 'leaves out a row only the first matches' do
        expect(kept.call('pine.kent', 'pine')).to be false
      end

      it 'leaves out a row only the second matches' do
        expect(kept.call('oak.dash', 'oak')).to be false
      end
    end

    context 'with a fork glob on the fork' do
      let(:fork_globs) { ['spr*'] }

      it 'keeps a fork whose fork the glob matches' do
        expect(kept.call('oak ⑂ sprout', 'oak')).to be true
      end

      it 'leaves out a row the glob does not match' do
        expect(kept.call('pine.dash', 'pine')).to be false
      end
    end

    context 'with a fork glob on the full name' do
      let(:fork_globs) { ['oak*'] }

      it 'keeps a fork whose full name the glob matches' do
        expect(kept.call('oak ⑂ sprout', 'oak')).to be true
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

    context 'with a dom and a fork group' do
      let(:dom) { 'fig' }
      let(:groups) { ['feat'] }
      let(:roster) { super().merge(fig_roster) }

      it 'keeps a row of the dom with the group' do
        expect(kept.call('otter ⑂ feat', 'fig')).to be true
      end

      it 'keeps a fork whose dom is a fork of the dom with the group' do
        expect(kept.call('crow ⑂ feat', 'fig ⑂ feat')).to be true
      end

      it 'leaves out a fork whose dom is another fork of the dom' do
        expect(kept.call('reed ⑂ feat', 'fig ⑂ bolt')).to be false
      end

      it 'leaves out a fork whose dom starts with the dom name' do
        expect(kept.call('figs ⑂ feat', 'figs ⑂ feat')).to be false
      end

      it 'leaves out a row with no dom' do
        expect(kept.call('gamma', nil)).to be false
      end
    end

    context 'with the dom of the parent and a fork group' do
      let(:dom) { 'plum' }
      let(:groups) { ['feat'] }
      let(:roster) { super().merge(fig_roster) }

      it 'leaves out a fork that lives in another dom' do
        expect(kept.call('crow ⑂ feat', 'fig ⑂ feat')).to be false
      end
    end

    context 'with a dom and a fork glob group' do
      let(:dom) { 'fig' }
      let(:groups) { ['fe*'] }
      let(:roster) { super().merge(fig_roster) }

      it 'keeps a fork whose dom is a fork of the dom the glob matches' do
        expect(kept.call('crow ⑂ feat', 'fig ⑂ feat')).to be true
      end
    end

    context 'with a dom and no fork group' do
      let(:dom) { 'fig' }
      let(:roster) { super().merge(fig_roster) }

      it 'leaves out a fork whose dom is a fork of the dom' do
        expect(kept.call('crow ⑂ feat', 'fig ⑂ feat')).to be false
      end
    end

    context 'with a dom and forks' do
      let(:dom) { 'fig' }
      let(:forks) { true }
      let(:roster) { super().merge(fig_roster) }

      it 'leaves out a fork whose dom is a fork of the dom' do
        expect(kept.call('crow ⑂ feat', 'fig ⑂ feat')).to be false
      end
    end

    context 'with a fork dom as the dom' do
      let(:dom) { 'fig ⑂ feat' }
      let(:roster) { super().merge(fig_roster) }

      it 'keeps a row whose dom is that fork dom' do
        expect(kept.call('crow ⑂ feat', 'fig ⑂ feat')).to be true
      end
    end
  end

  describe '#of_dom' do
    let(:kept) { Dude::Dudes::Lists::Keep.new([sut.of_dom('fig')]) }

    it 'keeps a row whose dom is the dom' do
      expect(kept.call('otter ⑂ feat', 'fig')).to be true
    end

    it 'leaves out a fork whose dom is a fork of the dom' do
      expect(kept.call('crow ⑂ feat', 'fig ⑂ feat')).to be false
    end
  end

  describe '#of_live' do
    let(:rows) { [{ 'name' => 'pine.kent ⑂ live' }] }
    let(:live) { Dude::Dudes::Lists::Keep.new([sut.of_live(rows)]) }

    it 'keeps a core dude that is not live' do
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
