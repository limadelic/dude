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
end
