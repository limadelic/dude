require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/brain/context'

describe Dude::StatusLine::Brain::Context do
  include RR::DSL

  let(:colors) { Dude::StatusLine::Format::COLORS }

  before { stub(ENV).[]('TERMINAL_EMULATOR') { nil } }

  describe '#to_s' do
    let(:sut) {
      described_class.new(percentage)
    }
    let(:bar) { sut.to_s.gsub(/\e\[[^m]*m/, '')[/🧠 ([▓░]+)/, 1] }

    context 'at 0%' do
      let(:percentage) { 0 }

      it('draws nine empty cells') { expect(bar).to eq('░' * 9) }

      it 'shows 0 filled blocks' do
        expect(bar.count("▓")).to eq(0)
      end
    end

    context 'at 33%' do
      let(:percentage) { 33 }

      it('draws three shaded cells') { expect(bar).to eq('▓▓▓░░░░░░') }

      it 'shows 3 filled blocks' do
        expect(bar.count("▓")).to eq(3)
      end
    end

    context 'at 66%' do
      let(:percentage) { 66 }

      it('draws six shaded cells') { expect(bar).to eq('▓▓▓▓▓▓░░░') }

      it 'shows 6 filled blocks' do
        expect(bar.count("▓")).to eq(6)
      end
    end

    context 'at 100%' do
      let(:percentage) { 100 }

      it('draws nine shaded cells') { expect(bar).to eq('▓' * 9) }

      it 'shows 9 filled blocks' do
        expect(bar.count("▓")).to eq(9)
      end
    end

    describe 'color coding' do
      def output_at(pct)
        described_class.new(pct).to_s
      end

      def painted(color, cells)
        "#{colors[color]}🧠 #{cells}#{colors[:reset]}"
      end

      {
        'yellow at lower bound' => [33, "\e[38;5;226m🧠 ▓▓▓░░░░░░\e[0m"],
        'yellow at upper bound' => [66, "\e[38;5;226m🧠 ▓▓▓▓▓▓░░░\e[0m"]
      }.each do |name, (pct, want)|
        it(name) { expect(output_at(pct)).to eq(want) }
      end

      it('is green just under the lower bound') do
        expect(output_at(32)).to eq("\e[32m🧠 ▓▓▓░░░░░░\e[0m")
      end

      it('is red just over the upper bound') do
        expect(output_at(67)).to eq("\e[31m🧠 ▓▓▓▓▓▓░░░\e[0m")
      end

      {
        'is green at 25%' => [25, :green, '▓▓░░░░░░░'],
        'is yellow at 50%' => [50, :yellow, '▓▓▓▓▓░░░░'],
        'is red at 80%' => [80, :red, '▓▓▓▓▓▓▓░░']
      }.each do |name, (pct, color, cells)|
        it(name) { expect(output_at(pct)).to eq(painted(color, cells)) }
      end
    end
  end

  describe '#to_s with a base' do
    let(:sut) { described_class.new(percentage, base) }
    let(:bar) { sut.to_s.gsub(/\e\[[^m]*m/, '')[/🧠 (.+)/, 1] }
    let(:percentage) { 50 }
    let(:base) { 10 }

    context 'with a big base' do
      let(:percentage) { 90 }
      let(:base) { 80 }

      it 'draws the base cells before the total' do
        expect(bar).to eq('███████▓░')
      end
    end

    context 'with a base bigger than the context' do
      let(:percentage) { 50 }
      let(:base) { 80 }
      let(:yellow_bar) { "\e[38;5;226m🧠 █████░░░░\e[0m" }

      it 'never draws more cells than the context' do
        expect(bar).to eq('█████░░░░')
      end

      it('paints the bar yellow') { expect(sut.to_s).to eq(yellow_bar) }
    end

    context 'when the base fills the same cells' do
      let(:percentage) { 52 }
      let(:base) { 50 }

      it('adds one shaded cell') { expect(bar).to eq('█████▓░░░') }
    end

    context 'with base plus total' do
      it 'draws the base, then the total, then the rest' do
        expect(bar).to eq('█▓▓▓▓░░░░')
      end
    end

    context 'when the base already fills all nine cells' do
      let(:percentage) { 96 }
      let(:base) { 95 }

      it('keeps the last cell shaded') { expect(bar).to eq('████████▓') }
    end

    context 'without a base' do
      let(:base) { 0 }

      it 'is the plain bar' do
        expect(sut.to_s).to eq(described_class.new(percentage).to_s)
      end
    end
  end

  describe 'feature rows' do
    def shown(pct)
      described_class.new(pct, pct).to_s
    end

    it 'shows 0% as empty cells in green' do
      expect(shown(0)).to eq("\e[32m🧠 ░░░░░░░░░\e[0m")
    end

    it 'shows 10% as one solid cell in green' do
      expect(shown(10)).to eq("\e[32m🧠 █░░░░░░░░\e[0m")
    end

    it 'shows 90% as eight solid cells in red' do
      expect(shown(90)).to eq("\e[31m🧠 ████████░\e[0m")
    end
  end
end
