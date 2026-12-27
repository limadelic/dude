require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/parentage'

describe Dude::Dudes::Parentage do
  let(:sut) { described_class.new(roster) }

  describe '.row' do
    let(:row) { described_class.row('a ⑂ b ⑂ c', 'x') }
    let(:expected) { { 'id' => 'x', 'parent' => 'a', 'fork' => 'b ⑂ c' } }

    it('keeps the whole fork name') { expect(row).to eq(expected) }
  end

  describe '#dom' do
    let(:roster) do
      super().merge(
        'oak' => { 'dom' => 'plum', 'type' => 'core' },
        'oak ⑂ fig' => { 'parent' => 'oak', 'fork' => 'fig' },
        'oak ⑂ elm' => { 'parent' => 'oak', 'fork' => 'elm', 'dom' => 'elm' }
      )
    end

    it('takes the parent dom') { expect(sut.dom('oak ⑂ fig')).to eq('plum') }
    it('keeps its own dom') { expect(sut.dom('oak ⑂ elm')).to eq('elm') }
  end

  let(:roster) do
    {
      'oak' => { 'dom' => 'oak', 'type' => 'core' },
      'oak ⑂ sprout' => {
        'dom' => 'oak', 'parent' => 'oak', 'fork' => 'sprout'
      },
      'oak ⑂ bud' => { 'dom' => 'oak', 'parent' => 'oak', 'fork' => 'fig' },
      'oak ⑂ mute' => { 'dom' => 'oak', 'parent' => 'oak' },
      'cedar' => { 'dom' => 'pine', 'type' => 'idol' },
      'cedar ⑂ kid' => {
        'dom' => 'pine', 'parent' => 'cedar', 'fork' => 'kid'
      },
      'pine ⑂ old' => { 'dom' => 'pine', 'type' => 'solo' },
      'cedar.kin' => { 'dom' => 'pine', 'parent' => 'cedar', 'fork' => 'kin' },
      'otter ⑂ feat' => {
        'dom' => 'otter', 'parent' => 'otter', 'fork' => 'feat'
      }
    }
  end

  describe '#fork?' do
    it 'is true for a roster row with a fork' do
      expect(sut.fork?('oak ⑂ sprout')).to be true
    end

    it 'is true for a roster row with a fork and no mark in its name' do
      expect(sut.fork?('cedar.kin')).to be true
    end

    it 'is false for a roster row without a fork' do
      expect(sut.fork?('oak')).to be false
    end

    it 'is false for a roster row with a parent and no fork' do
      expect(sut.fork?('oak ⑂ mute')).to be false
    end

    it 'is false for a roster row named with the mark and no fork' do
      expect(sut.fork?('pine ⑂ old')).to be false
    end

    it 'is false for a live row named with the mark and no row' do
      expect(sut.fork?('oak ⑂ bloom')).to be false
    end

    it 'is false for a live row without the mark' do
      expect(sut.fork?('zed')).to be false
    end
  end

  describe '#parent' do
    it 'gives the parent of a roster fork' do
      expect(sut.parent('oak ⑂ sprout')).to eq('oak')
    end

    it 'gives nothing for a live fork with no row' do
      expect(sut.parent('oak ⑂ bloom')).to be_nil
    end

    it 'gives nothing for a roster core' do
      expect(sut.parent('oak')).to be_nil
    end
  end

  describe '#fork_named?' do
    it 'matches a fork by its full name' do
      expect(sut.fork_named?('oak ⑂ sprout', 'oak ⑂ sprout')).to be true
    end

    it 'matches a fork by its fork' do
      expect(sut.fork_named?('oak ⑂ sprout', 'sprout')).to be true
    end

    it 'matches a fork by a fork that is not in its name' do
      expect(sut.fork_named?('oak ⑂ bud', 'fig')).to be true
    end

    it 'leaves out a fork by the text after the mark when it is not its fork' do
      expect(sut.fork_named?('oak ⑂ bud', 'bud')).to be false
    end

    it 'leaves out a fork by a part of its suffix' do
      expect(sut.fork_named?('oak ⑂ sprout', 'sprou')).to be false
    end

    it 'leaves out a fork by its parent' do
      expect(sut.fork_named?('oak ⑂ sprout', 'oak')).to be false
    end

    it 'leaves out a dude that is not a fork' do
      expect(sut.fork_named?('oak', 'oak')).to be false
    end

    it 'leaves out a live fork with no row' do
      expect(sut.fork_named?('oak ⑂ bloom', 'bloom')).to be false
    end

    it 'matches a fork by a glob on its fork' do
      expect(sut.fork_named?('otter ⑂ feat', 'fe*')).to be true
    end

    it 'matches a fork by a glob on its full name' do
      expect(sut.fork_named?('otter ⑂ feat', 'ott*')).to be true
    end

    it 'leaves out a fork by a glob that matches neither name' do
      expect(sut.fork_named?('otter ⑂ feat', 'fi*')).to be false
    end

    it 'leaves out a dude that is not a fork by a glob' do
      expect(sut.fork_named?('oak', 'o*')).to be false
    end
  end

  describe '#origin' do
    let(:roster) do
      super().merge(
        'pine.cedar' => { 'dom' => 'pine', 'type' => 'idol' },
        'pine.cedar ⑂ bud' => {
          'dom' => 'pine', 'parent' => 'pine.cedar', 'fork' => 'bud'
        },
        'kin.cedar' => { 'dom' => 'pine', 'type' => 'core' }
      )
    end

    it 'gives a dotted core its own name' do
      expect(sut.origin('kin.cedar')).to eq('kin.cedar')
    end

    it 'gives the dude itself' do
      expect(sut.origin('oak')).to eq('oak')
    end

    it 'gives the core of a fork of a core' do
      expect(sut.origin('oak ⑂ sprout')).to eq('oak')
    end

    it 'gives the idol of a dom clone' do
      expect(sut.origin('pine.cedar')).to eq('cedar')
    end

    it 'gives the idol of a fork of a dom clone' do
      expect(sut.origin('pine.cedar ⑂ bud')).to eq('cedar')
    end

    it 'gives the parent of a fork with a dotted name' do
      expect(sut.origin('cedar.kin')).to eq('cedar')
    end

    context 'with a dom clone whose core is not an idol' do
      let(:clone) { 'pine.cedar' }
      let(:roster) do
        {
          'pine.cedar' => { 'dom' => 'pine', 'type' => 'idol' },
          'cedar' => { 'dom' => 'pine', 'type' => 'core' }
        }
      end

      it('keeps the clone name') { expect(sut.origin(clone)).to eq(clone) }
    end

    context 'with a dom clone whose name has two dots' do
      let(:clone) { 'pine.cedar.x' }
      let(:idol) { 'cedar.x' }
      let(:roster) do
        {
          'pine.cedar.x' => { 'dom' => 'pine', 'type' => 'idol' },
          'cedar.x' => { 'dom' => 'pine', 'type' => 'idol' }
        }
      end

      it('gives the idol') { expect(sut.origin(clone)).to eq(idol) }
    end
  end

  describe '#kind' do
    it 'gives the type of a dude' do
      expect(sut.kind('cedar')).to eq('idol')
    end

    it 'gives the type of the parent for a roster fork' do
      expect(sut.kind('cedar ⑂ kid')).to eq('idol')
    end

    it 'gives nothing for a live fork with no row' do
      expect(sut.kind('oak ⑂ bloom')).to be_nil
    end

    it 'gives nothing for a fork whose parent is not in the roster' do
      expect(sut.kind('zed ⑂ x')).to be_nil
    end
  end

  describe '#local_word' do
    let(:roster) do
      super().merge(
        'lark' => { 'dom' => 'lark', 'type' => 'solo' },
        'rook' => { 'dom' => 'rook', 'type' => 'don' },
        'wren' => { 'dom' => 'wren', 'type' => 'drone' }
      )
    end

    it 'gives nothing for a don' do
      expect(sut.local_word('rook')).to be_nil
    end

    it 'gives nothing for an unknown type' do
      expect(sut.local_word('wren')).to be_nil
    end

    it 'gives role for the own local of an idol' do
      expect(sut.local_word('cedar')).to eq('role')
    end

    it 'gives role for the own local of a core' do
      expect(sut.local_word('oak')).to eq('role')
    end

    it 'gives gig for the own local of a solo' do
      expect(sut.local_word('lark')).to eq('gig')
    end

    it 'gives nothing for the local of a fork' do
      expect(sut.local_word('oak ⑂ sprout')).to be_nil
    end

    it 'gives nothing for the local of a dom clone' do
      expect(sut.local_word('pine.cedar')).to be_nil
    end
  end

  describe '#named?' do
    let(:roster) do
      super().merge(
        'pine.kent' => { 'dom' => 'pine', 'type' => 'idol' },
        'pine.kent ⑂ mint' => {
          'dom' => 'pine', 'parent' => 'pine.kent', 'fork' => 'mint'
        },
        'pine.dash' => { 'dom' => 'pine', 'type' => 'idol' },
        'pine.dash ⑂ spark' => {
          'dom' => 'pine', 'parent' => 'pine.dash', 'fork' => 'spark'
        },
        'pine.oak' => { 'dom' => 'pine', 'type' => 'core' },
        'benito' => { 'dom' => 'benito', 'type' => 'idol' },
        'elita.benito' => { 'dom' => 'elita', 'type' => 'idol' },
        'elita.benito ⑂ sprout' => {
          'dom' => 'elita', 'parent' => 'elita.benito', 'fork' => 'sprout'
        }
      )
    end

    it 'matches an idol by its full name, not by the role of its dom clones' do
      expect(sut.named?('benito', 'benito', false)).to be true
    end

    it 'leaves out a dom clone of an idol that has the full name' do
      expect(sut.named?('elita.benito', 'benito', false)).to be false
    end

    it 'leaves out a core by its role' do
      expect(sut.named?('pine.oak', 'oak', false)).to be false
    end

    it 'matches a core by its full name' do
      expect(sut.named?('pine.oak', 'pine.oak', false)).to be true
    end

    it 'matches a dude by its full name' do
      expect(sut.named?('pine.kent', 'pine.kent', false)).to be true
    end

    it 'matches a dude by its role' do
      expect(sut.named?('pine.kent', 'kent', false)).to be true
    end

    it 'leaves out a dude with another role' do
      expect(sut.named?('pine.dash', 'kent', false)).to be false
    end

    it 'leaves out a partial role' do
      expect(sut.named?('pine.kent', 'ken', false)).to be false
    end

    it 'leaves out a fork when forks are not asked' do
      expect(sut.named?('pine.kent ⑂ mint', 'kent', false)).to be false
    end

    it 'matches a fork by the role of its parent when forks are asked' do
      expect(sut.named?('pine.kent ⑂ mint', 'kent', true)).to be true
    end

    it 'matches a fork by the full name of its parent when forks are asked' do
      expect(sut.named?('pine.kent ⑂ mint', 'pine.kent', true)).to be true
    end

    it 'leaves out a fork of another role when forks are asked' do
      expect(sut.named?('pine.dash ⑂ spark', 'kent', true)).to be false
    end

    it 'leaves out a dude that is not a fork when forks are asked' do
      expect(sut.named?('pine.kent', 'kent', true)).to be false
    end

    it 'leaves out a live fork with no row when forks are asked' do
      expect(sut.named?('oak ⑂ bloom', 'oak', true)).to be false
    end

    it 'matches a clone fork by its idol full name when forks are asked' do
      expect(sut.named?('elita.benito ⑂ sprout', 'benito', true)).to be true
    end
  end
end
