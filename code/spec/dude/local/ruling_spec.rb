require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/ruling'

describe Dude::Local::Ruling do
  describe '.line' do
    it 'writes the clean words as a dash line' do
      expect(described_class.line('ship the parser')).to eq('- ship the parser')
    end

    it 'swaps double quotes for single quotes' do
      expect(described_class.line('say "no"')).to eq("- say 'no'")
    end
  end

  describe '.riley' do
    it 'writes the clean words in quotes' do
      expect(described_class.riley('ship the demo')).to eq('"ship the demo"')
    end
  end
end
