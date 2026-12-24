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

  describe '.fork_named?' do
    it 'matches a dom fork by its full name' do
      name = 'oak ⑂ sprout'
      expect(described_class.fork_named?(name, name)).to be true
    end

    it 'matches a dom fork by the text after the mark' do
      expect(described_class.fork_named?('oak ⑂ sprout', 'sprout')).to be true
    end

    it 'leaves out a dom fork by its parent' do
      expect(described_class.fork_named?('oak ⑂ sprout', 'oak')).to be false
    end

    it 'leaves out a dom without the mark' do
      expect(described_class.fork_named?('oak', 'oak')).to be false
    end

    it 'matches a dom fork by a glob on the text after the mark' do
      expect(described_class.fork_named?('fig ⑂ feat', 'fe*')).to be true
    end

    it 'matches a dom fork by a glob on its full name' do
      expect(described_class.fork_named?('fig ⑂ feat', 'fig*')).to be true
    end

    it 'leaves out a dom fork by a glob that matches neither name' do
      expect(described_class.fork_named?('fig ⑂ dew', 'fe*')).to be false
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
