require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/no_dom'

describe Dude::Dudes::NoDom do
  let(:pairs) { [['wren', 'w'], ['finch', 'f']] }
  let(:sorted) { [['finch', 'f'], ['wren', 'w']] }

  describe '#head with no doms' do
    it 'gives the roster and the live pairs in one list by name' do
      expect(described_class.new([]).head(pairs, [['oak', 'o']]))
        .to eq([[nil, [['finch', 'f'], ['oak', 'o'], ['wren', 'w']]]])
    end

    it 'gives nothing when there are no pairs' do
      expect(described_class.new([]).head([], [])).to eq([])
    end
  end

  describe '#head with doms' do
    it 'gives the roster pairs sorted by name under no heading' do
      expect(described_class.new([{ 'name' => 'plum' }]).head(pairs, []))
        .to eq([[nil, sorted]])
    end

    it 'leaves the live pairs out' do
      expect(described_class.new([{ 'name' => 'plum' }]).head([], pairs))
        .to eq([])
    end
  end

  describe '#tail' do
    it 'gives the live pairs sorted by name under the no dom heading' do
      expect(described_class.new([{ 'name' => 'plum' }]).tail(pairs))
        .to eq([['❔ no dom', sorted]])
    end

    it 'gives nothing when there are no doms' do
      expect(described_class.new([]).tail(pairs)).to eq([])
    end

    it 'gives nothing when there are no live pairs' do
      expect(described_class.new([{ 'name' => 'plum' }]).tail([])).to eq([])
    end
  end
end
