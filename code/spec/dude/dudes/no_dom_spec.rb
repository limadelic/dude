require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/no_dom'

describe Dude::Dudes::NoDom do
  let(:pairs) { [['wren', 'w'], ['finch', 'f']] }

  describe '#roster' do
    it 'gives the pairs sorted by name under no heading' do
      expect(described_class.new([]).roster(pairs))
        .to eq([[nil, [['finch', 'f'], ['wren', 'w']]]])
    end

    it 'gives nothing when there are no pairs' do
      expect(described_class.new([]).roster([])).to eq([])
    end
  end

  describe '#live' do
    it 'gives the pairs under the no dom heading when doms exist' do
      expect(described_class.new([{ 'name' => 'plum' }]).live(pairs))
        .to eq([['❔ no dom', pairs]])
    end

    it 'gives the pairs under no heading when there are no doms' do
      expect(described_class.new([]).live(pairs)).to eq([[nil, pairs]])
    end

    it 'gives nothing when there are no pairs' do
      expect(described_class.new([{ 'name' => 'plum' }]).live([])).to eq([])
    end
  end
end
