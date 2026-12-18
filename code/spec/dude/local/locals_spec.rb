require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/locals'

describe Dude::Local::Locals do
  let(:sut) { described_class.new(lines) }
  let(:lines) do
    [
      "- a: x\n", "# Locals\n", "- pro: /zorb/x.md\n", "## Rulings\n",
      "- old: x\n"
    ]
  end

  describe '#rulings' do
    it 'holds every line except the Locals rows' do
      expect(sut.rulings).to eq([0, 1, 3, 4])
    end

    context 'when a bare hash line ends the Locals section' do
      let(:lines) { "# Locals\n- a: x\n#\n- b: y\n".split("\n") }

      it 'holds the row after the hash line as a ruling' do
        expect(sut.rulings).to eq([0, 2, 3])
      end
    end

    context 'when the Locals heading has a trailing space' do
      let(:lines) { "# Locals \n- a: x\n## Rulings\n- b: y\n".split("\n") }

      it 'holds the row under Rulings as a ruling' do
        expect(sut.rulings).to eq([0, 2, 3])
      end
    end
  end

  describe '#outside' do
    context 'when the line is inside the Locals section' do
      it 'moves the line above the heading' do
        expect(sut.outside(2)).to eq(1)
      end
    end

    context 'when the line is at the end of the Locals section' do
      let(:lines) { ["# Locals\n", "- pro: x\n"] }

      it 'moves the line above the heading' do
        expect(sut.outside(2)).to eq(0)
      end
    end

    context 'when the line is after the Locals section' do
      it 'keeps the line' do
        expect(sut.outside(4)).to eq(4)
      end
    end

    context 'when there is no Locals section' do
      let(:lines) { ["- old: x\n"] }

      it 'keeps the line' do
        expect(sut.outside(1)).to eq(1)
      end
    end
  end
end
