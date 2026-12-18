require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/parentage'

describe Dude::Silo::Parentage do
  let(:sut) { described_class.new(roster) }
  let(:roster) do
    {
      'oak' => { 'dom' => 'oak', 'type' => 'core' },
      'oak ⑂ sprout' => { 'dom' => 'oak', 'parent' => 'oak' },
      'cedar' => { 'dom' => 'pine', 'type' => 'idol' },
      'cedar ⑂ kid' => { 'dom' => 'pine', 'parent' => 'cedar' },
      'pine ⑂ old' => { 'dom' => 'pine', 'type' => 'solo' },
      'cedar.kin' => { 'dom' => 'pine', 'parent' => 'cedar' }
    }
  end

  describe '#fork?' do
    it 'is true for a roster row with a parent' do
      expect(sut.fork?('oak ⑂ sprout')).to be true
    end

    it 'is true for a roster row with a parent and no mark in its name' do
      expect(sut.fork?('cedar.kin')).to be true
    end

    it 'is false for a roster row without a parent' do
      expect(sut.fork?('oak')).to be false
    end

    it 'is false for a roster row named with the mark and no parent' do
      expect(sut.fork?('pine ⑂ old')).to be false
    end

    it 'is true for a live row named with the mark' do
      expect(sut.fork?('oak ⑂ bloom')).to be true
    end

    it 'is false for a live row without the mark' do
      expect(sut.fork?('zed')).to be false
    end
  end

  describe '#parent' do
    it 'gives the parent of a roster fork' do
      expect(sut.parent('oak ⑂ sprout')).to eq('oak')
    end

    it 'gives the name before the mark of a live fork' do
      expect(sut.parent('oak ⑂ bloom')).to eq('oak')
    end

    it 'gives nothing for a roster core' do
      expect(sut.parent('oak')).to be_nil
    end
  end

  describe '#kind' do
    it 'gives the type of a silo' do
      expect(sut.kind('cedar')).to eq('idol')
    end

    it 'gives the type of the parent for a roster fork' do
      expect(sut.kind('cedar ⑂ kid')).to eq('idol')
    end

    it 'gives the type of the parent for a live fork' do
      expect(sut.kind('oak ⑂ bloom')).to eq('core')
    end

    it 'gives nothing for a fork whose parent is not in the roster' do
      expect(sut.kind('zed ⑂ x')).to be_nil
    end
  end

  describe '#matches?' do
    it 'keeps any silo when no type and no forks are asked' do
      expect(sut.matches?('oak', nil, false)).to be true
    end

    it 'keeps a fork of the asked type' do
      expect(sut.matches?('cedar ⑂ kid', 'idol', false)).to be true
    end

    it 'leaves out a silo of another type' do
      expect(sut.matches?('oak', 'idol', false)).to be false
    end

    it 'leaves out a silo that is not a fork when forks are asked' do
      expect(sut.matches?('oak', nil, true)).to be false
    end

    it 'keeps a fork of any type when only forks are asked' do
      expect(sut.matches?('oak ⑂ sprout', nil, true)).to be true
    end
  end
end
