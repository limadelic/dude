require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/size'

describe Dude::Local::Size do
  let(:emoji) { "\u{1F600}" }

  describe '.of' do
    it 'counts one unit per character' do
      expect(described_class.of('ab')).to eq(2)
    end

    it 'counts a character above the BMP as two units' do
      expect(described_class.of(emoji)).to eq(2)
    end
  end

  describe '.cut' do
    it 'keeps the characters that fit the limit' do
      expect(described_class.cut('abcdef', 3)).to eq('abc')
    end

    it 'keeps a character that fits exactly' do
      expect(described_class.cut('abc', 3)).to eq('abc')
    end

    it 'stops before a character above the BMP that does not fit' do
      expect(described_class.cut("a#{emoji}b", 2)).to eq('a')
    end
  end
end
