require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/ruling'

describe Dude::Local::Ruling do
  describe '.line' do
    it 'writes the key and the clean words as a dash line' do
      expect(described_class.line('dude', 'ship the parser')).to eq(
        '- dude: ship the parser'
      )
    end

    it 'swaps double quotes for single quotes' do
      expect(described_class.line('dude', 'say "no"')).to eq("- dude: say 'no'")
    end
  end

  describe '.riley' do
    it 'writes the clean words in quotes' do
      expect(described_class.riley('ship the demo')).to eq('"ship the demo"')
    end
  end
end
