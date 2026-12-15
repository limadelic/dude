require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/ruling'

describe Dude::Compact::Ruling do
  let(:row) { 'Dec 4 10:00 AM ship the parser' }
  let(:learned) {
    { 'id-1' => { 'text' => 'ship the parser', 'ruling' => true } }
  }

  describe '.lines' do
    it 'builds a line for each ask that has a cleaned text' do
      expect(described_class.lines([['id-1', row]], learned)).to eq(
        ['- the human, Dec 4: "ship the parser"']
      )
    end

    it 'gives nil for an ask with no cleaned text' do
      expect(described_class.lines([['id-2', row]], learned)).to eq([nil])
    end
  end

  describe '.line' do
    it 'takes the date from the timestamp and the text as given' do
      expect(described_class.line(row, 'ship it')).to eq(
        '- the human, Dec 4: "ship it"'
      )
    end

    it 'gives nil for an empty text' do
      expect(described_class.line(row, '')).to be_nil
    end

    it 'gives nil for a row with no timestamp' do
      expect(described_class.line('ship it', 'ship it')).to be_nil
    end
  end
end
