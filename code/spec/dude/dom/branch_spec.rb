require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/branch'

describe Dude::Dom::Branch do
  describe '.parent' do
    it 'gives the name before the mark of a dom fork' do
      expect(described_class.parent('oak ⑂ sprout')).to eq('oak')
    end

    it 'gives nothing for a dom without the mark' do
      expect(described_class.parent('oak')).to be_nil
    end
  end

  describe '.fork?' do
    it 'is true for a dom named with the mark' do
      expect(described_class.fork?('oak ⑂ sprout')).to be true
    end

    it 'is false for a dom without the mark' do
      expect(described_class.fork?('oak')).to be false
    end
  end

  describe '.label' do
    it 'gives the text after the mark of a dom fork' do
      expect(described_class.label('oak ⑂ sprout')).to eq('sprout')
    end

    it 'gives the whole name of a dom without the mark' do
      expect(described_class.label('oak')).to eq('oak')
    end
  end
end
