require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/riley_section'

describe Dude::Local::RileySection do
  let(:sut) { described_class.new(lines) }
  let(:lines) { ['## Riley', '- old: x'] }
  let(:ask) { '"new"' }

  describe '#edit' do
    context 'when the ask replaces the body' do
      it 'holds the ask as the only riley row' do
        expect(sut.edit(ask, [])).to eq(['## Riley', ask])
      end
    end

    context 'when the ask is appended' do
      it 'keeps the old row and adds the ask' do
        expect(sut.edit(nil, [ask])).to eq(['## Riley', '- old: x', ask])
      end
    end

    context 'when the body has blank rows and another heading follows' do
      let(:lines) { ['## Riley', '', '- old: x', '', '## Other', 'x'] }

      it 'drops the blank rows and keeps a gap before the heading' do
        expect(sut.edit(nil, [ask])).to eq(
          ['## Riley', '- old: x', ask, '', '## Other', 'x']
        )
      end
    end

    context 'when the heading has trailing spaces' do
      let(:lines) { ['## Riley ', '- old: x'] }

      it 'finds the section' do
        expect(sut.edit(ask, [])).to eq(['## Riley ', ask])
      end
    end

    context 'when there is no riley section' do
      let(:lines) { ['## Rulings', '- old: x'] }

      it 'keeps the lines' do
        expect(sut.edit(ask, [ask])).to eq(lines)
      end
    end

    context 'when there is nothing to change' do
      it 'keeps the lines' do
        expect(sut.edit(nil, [])).to eq(lines)
      end
    end
  end
end
