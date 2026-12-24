require_relative '../spec_helper'
require_relative '../../lib/dude/name'

describe Dude::Name do
  describe '.good?' do
    it 'takes a plain name and a name with a dot' do
      expect(described_class.good?('lime')).to be(true)
      expect(described_class.good?('lime.birch')).to be(true)
    end

    it 'takes a fork name of two good parts' do
      expect(described_class.good?('lime ⑂ feat')).to be(true)
    end

    it 'refuses an empty name' do
      expect(described_class.good?('')).to be(false)
    end

    it 'refuses a name with a dash, a star, a space or a fork mark' do
      ['rob-in', 'robin*', 'rob in', 'lime ⑂', '-rm'].each do |name|
        expect(described_class.good?(name)).to be(false)
      end
    end

    it 'refuses each word of the set' do
      words = %w[solo fork dom color core idol don silo new on off rm mv ls]
      words.each do |word|
        expect(described_class.good?(word)).to be(false)
      end
    end
  end
end
