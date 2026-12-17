require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/profanity'

describe Dude::Local::Profanity do
  describe '.in?' do
    it 'finds a swear word with a suffix' do
      expect(described_class.in?('this fucking parser')).to be true
    end

    it 'finds a swear word in any case' do
      expect(described_class.in?('Shit happens')).to be true
    end

    it 'ignores a word that only starts like a swear word' do
      expect(described_class.in?('putative parser')).to be false
    end

    it 'ignores clean words' do
      expect(described_class.in?('ship the parser')).to be false
    end
  end
end
