require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/dude_list'

module Dude
  module StatusLine
    describe DudeList do
      let(:yellow) { Format::COLORS[:bg_yellow] }
      let(:red) { Format::COLORS[:bg_red] }
      let(:reset) { Format::COLORS[:reset] }
      let(:dudes) do
        { 'dude-1' => [10, 1.0], 'dude-2' => [10, 1.0], 'dude-3' => [10, 1.0] }
      end
      let(:roster) do
        {
          'dude' => { 'id' => 'dude-1', 'emoji' => '🧙' },
          'other_dude' => { 'id' => 'dude-2', 'emoji' => '🎯' },
          'third' => { 'id' => 'dude-3', 'emoji' => '🔥' }
        }
      end

      let(:dude_usage) do
        Object.new.tap do |usage|
          stub(usage).instance_variable_get(:@sessions_to_dudes) do
            dudes.keys.to_h { |id| ["session-#{id}", id] }
          end
          dudes.each { |id, (_, ratio)| stub(usage).ratio(id) { ratio } }
          stub(usage).active_count do
            dudes.values.count { |cost, _| cost.positive? }
          end
        end
      end

      let(:registry) do
        Object.new.tap do |reg|
          stub(reg).instance_variable_get(:@roster) { roster }
          roster.each do |name, row|
            stub(reg).emoji(name) { row['emoji'] }
            stub(reg).dude_id(name) { row['id'] }
          end
        end
      end

      let(:sut) { described_class.new(dude_usage, registry) }
      let(:shown) { "#{yellow}🧙#{reset}" }

      describe '#call' do
        context 'when every dude runs under twice the average' do
          it('is empty') { expect(sut.call).to eq('') }
        end

        context 'when a dude runs at twice the average' do
          let(:dudes) do
            {
              'dude-1' => [20, 2.0], 'dude-2' => [10, 1.0],
              'dude-3' => [5, 0.5], 'dude-4' => [5, 0.5]
            }
          end

          it('paints its emoji yellow') { expect(sut.call).to eq(shown) }
        end

        context 'when a dude runs at three times the average' do
          let(:dudes) do
            {
              'dude-1' => [30, 3.0], 'dude-2' => [4, 0.4],
              'dude-3' => [3, 0.3], 'dude-4' => [3, 0.3]
            }
          end

          let(:shown) { "#{red}🧙#{reset}" }

          it('paints its emoji red') { expect(sut.call).to eq(shown) }
        end

        context 'when a dude has sessions but no spend' do
          let(:dudes) do
            {
              'dude-1' => [20, 2.0], 'dude-2' => [5, 0.5],
              'dude-3' => [5, 0.5], 'dude-4' => [0, nil]
            }
          end

          it('skips the dude with no spend') { expect(sut.call).to eq(shown) }
        end

        context 'when two dudes are hot' do
          let(:dudes) do
            {
              'dude-1' => [600, 2.4], 'dude-2' => [500, 2.0],
              'dude-3' => [100, 0.4], 'dude-4' => [100, 0.4],
              'dude-5' => [100, 0.4], 'dude-6' => [100, 0.4]
            }
          end

          let(:roster) do
            {
              'other_dude' => { 'id' => 'dude-2', 'emoji' => '🎯' },
              'dude' => { 'id' => 'dude-1', 'emoji' => '🧙' }
            }
          end

          let(:shown) { "#{yellow}🎯#{reset}#{yellow}🧙#{reset}" }

          it('lists them in roster order') { expect(sut.call).to eq(shown) }
        end

        context 'when six dudes are hot' do
          let(:dudes) { silo_dudes(6, 13, 140, 10, 70.0) }
          let(:roster) { silo_roster }

          it('shows all six with no +N') do
            expect(sut.call).to eq(yellow_cells(6))
          end
        end

        context 'when seven dudes are hot' do
          let(:dudes) { silo_dudes(7, 15, 160, 10, 80.0) }
          let(:roster) { silo_roster }
          let(:shown) { "#{yellow_cells(6)}+1" }

          it('shows six and +1') { expect(sut.call).to eq(shown) }
        end

        context 'when a hot dude has no emoji' do
          let(:dudes) do
            {
              'dude-1' => [80, 2.0], 'dude-2' => [80, 2.0],
              'dude-3' => [80, 2.0], 'dude-4' => [10, 0.25],
              'dude-5' => [10, 0.25], 'dude-6' => [10, 0.25],
              'dude-7' => [10, 0.25]
            }
          end

          let(:roster) do
            {
              'dude' => { 'id' => 'dude-1', 'emoji' => '🧙' },
              'other_dude' => { 'id' => 'dude-2' },
              'third' => { 'id' => 'dude-3', 'emoji' => '🔥' }
            }
          end

          let(:shown) { "#{yellow}🧙#{reset}#{yellow}🔥#{reset}" }

          it('skips the dude with no emoji') { expect(sut.call).to eq(shown) }
        end

        context 'when other is hot' do
          let(:dudes) do
            {
              'dude-1' => [30, 0.6],
              'dude-2' => [20, 0.4],
              'other' => [100, 2.0]
            }
          end

          let(:roster) do
            super().merge('other' => { 'id' => 'other', 'emoji' => '❓' })
          end

          it('leaves other out') { expect(sut.call).to eq('') }
        end
      end

      def silo_dudes(hot, count, hot_cost, cold_cost, average)
        (1..count).to_h do |i|
          row = i <= hot ? [hot_cost, 2.0] : [cold_cost, cold_cost / average]
          ["silo-#{i}", row]
        end
      end

      def silo_roster
        (1..15).to_h do |i|
          ["silo-#{i}", { 'id' => "silo-#{i}", 'emoji' => keycap(i) }]
        end
      end

      def yellow_cells(count)
        (1..count).map { |i| "#{yellow}#{keycap(i)}#{reset}" }.join
      end

      def keycap(index)
        "#{index}\uFE0F\u20E3"
      end
    end
  end
end
