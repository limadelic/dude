require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/bar/line/context'

module Dude
  module Interface
    describe Bar::Line::Context do
      let(:colors) { Bar::Line::Format::COLORS }
      let(:terminal) { nil }

      before { stub(Env).[]('TERMINAL_EMULATOR') { terminal } }

      def output_at(pct, base = 0)
        described_class.new(pct, base).to_s
      end

      def painted(color, cells)
        "#{colors[color]}🧠 #{cells}#{colors[:reset]}"
      end

      describe '#to_s' do
        context 'in JetBrains' do
          let(:terminal) { 'JetBrains-JediTerm' }
          let(:padded) { painted(:yellow, ' ▓▓▓░░░░░░') }

          it('pads the emoji') { expect(output_at(33)).to eq(padded) }
        end

        describe 'color coding' do
          {
            'draws nine empty cells in green' => [0, :green, '░' * 9],
            'draws nine shaded cells in red' => [100, :red, '▓' * 9],
            'yellow at lower bound' => [33, :yellow, '▓▓▓░░░░░░'],
            'yellow at upper bound' => [66, :yellow, '▓▓▓▓▓▓░░░'],
            'is green just under the lower bound' => [32, :green, '▓▓▓░░░░░░'],
            'is red just over the upper bound' => [67, :red, '▓▓▓▓▓▓░░░'],
            'is green at 25%' => [25, :green, '▓▓░░░░░░░'],
            'is yellow at 50%' => [50, :yellow, '▓▓▓▓▓░░░░'],
            'is red at 80%' => [80, :red, '▓▓▓▓▓▓▓░░']
          }.each do |name, (pct, color, cells)|
            it(name) { expect(output_at(pct)).to eq(painted(color, cells)) }
          end
        end
      end

      describe '#to_s with a base' do
        {
          'draws the base cells before the total' =>
            [90, 80, :red, '███████▓░'],
          'caps the cells at the context' => [50, 80, :yellow, '█████░░░░'],
          'adds one shaded cell' => [52, 50, :yellow, '█████▓░░░'],
          'draws base, total, then the rest' => [50, 10, :yellow, '█▓▓▓▓░░░░'],
          'keeps the last cell shaded' => [96, 95, :red, '████████▓']
        }.each do |name, (pct, base, color, cells)|
          it(name) { expect(output_at(pct, base)).to eq(painted(color, cells)) }
        end
      end

      describe 'with the base equal to the total' do
        def shown(pct)
          described_class.new(pct, pct).to_s
        end

        {
          'shows 10% as one solid cell in green' => [10, :green, '█░░░░░░░░'],
          'shows 90% as eight solid cells in red' => [90, :red, '████████░']
        }.each do |name, (pct, color, cells)|
          it(name) { expect(shown(pct)).to eq(painted(color, cells)) }
        end
      end
    end
  end
end
