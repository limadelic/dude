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
      'oak ⑂ sprout' => {
        'dom' => 'oak', 'parent' => 'oak', 'fork' => 'sprout'
      },
      'pine.kent ⑂ live' => {
        'dom' => 'pine', 'parent' => 'pine.kent', 'fork' => 'live'
      }
    }
  end

  describe '#of_dom' do
    let(:kept) { Dude::Silo::Keep.new([sut.of_dom('fig')]) }

    it 'keeps a row whose dom is the dom' do
      expect(kept.call('otter ⑂ feat', 'fig')).to be true
    end

    it 'leaves out a fork whose dom is a fork of the dom' do
      expect(kept.call('crow ⑂ feat', 'fig ⑂ feat')).to be false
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
