require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/ruling'

describe Dude::Compact::Ruling do
  let(:row) { 'Dec 4 10:00 AM ship the parser, you know' }

  describe '.line' do
    it 'dates the ruling with the ask and keeps its raw text' do
      expect(described_class.line(row)).to eq(
        '- Dec 4, the human: "ship the parser, you know"'
      )
    end

    it 'keeps the swearing and the spelling of the raw text' do
      raw = 'Dec 4 10:00 AM wat the f*ck, shpi the parser'
      expect(described_class.line(raw)).to eq(
        '- Dec 4, the human: "wat the f*ck, shpi the parser"'
      )
    end

    it 'gives nil for a row with no timestamp' do
      expect(described_class.line('ship it')).to be_nil
    end
  end
end
