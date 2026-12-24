require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/parentage'

describe Dude::Silo::Parentage do
  let(:sut) { described_class.new(roster) }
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

    it 'gives the silo itself' do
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
  end

  describe '#kind' do
    it 'gives the type of a silo' do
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
end
