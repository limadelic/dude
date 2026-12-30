require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/bar/line/pomo_piece'

module Dude
  module Interface
    describe Bar::Line::PomoPiece do
      let(:now) { 1_000_000 }
      let(:state) { Object.new }
      let(:reading) { ['default', now + 1500, 1] }
      let(:sut) { described_class.new(state: state) }
      let(:shown) { strip(sut.to_s) }

      before { stub(state).read { reading } }
      before { stub(Clock).now { Time.at(now) } }

      def strip(s)
        s.gsub(/\e\[[0-9;]*m/, '')
      end

      describe '#to_s' do
        context 'with no file' do
          let(:reading) { nil }

          it('returns nil when no file') { expect(sut.to_s).to be_nil }
        end

        context 'when expired' do
          let(:reading) { ['default', now - 100, 1] }

          it('returns nil when expired') { expect(sut.to_s).to be_nil }
        end

        context 'with an active default timer' do
          let(:red) { "\e[31m🍅 ░░░░░░░░░\e[0m" }

          it('renders a red tomato') { expect(sut.to_s).to eq(red) }
          it('renders an empty bar') { expect(shown).to eq('🍅 ░░░░░░░░░') }
        end

        context 'when progress is near completion' do
          let(:reading) { ['default', now + 10, 1] }

          it('shows near completion') { expect(shown).to eq('🍅 █████████') }
        end

        context 'when paused' do
          let(:reading) { ['paused', now + 100, 2] }
          let(:paused) { "\e[31m🍅 paused\e[0m" }

          it('renders a red pause') { expect(sut.to_s).to eq(paused) }
        end

        context 'with an active break timer' do
          let(:reading) { ['break', now + 100, 1] }
          let(:green) { "\e[32m🍏 ██████░░░\e[0m" }

          it('renders a green apple') { expect(sut.to_s).to eq(green) }
        end

        context 'with a long break timer' do
          let(:reading) { ['long break', now + 100, 1] }
          let(:green) { "\e[32m🍏 ████████░\e[0m" }

          it('renders a long green apple') { expect(sut.to_s).to eq(green) }
        end

        context 'with an unknown timer type' do
          let(:reading) { ['unknown', now + 100, 1] }
          let(:red) { "\e[31m🍅 ████████░\e[0m" }

          it('renders unknown types as tomato') { expect(sut.to_s).to eq(red) }
        end
      end

      describe 'a long break' do
        [
          [0, '░░░░░░░░░'],
          [4, '██░░░░░░░'],
          [8, '█████░░░░'],
          [12, '███████░░']
        ].each do |min, cells|
          context "after #{min} minutes" do
            let(:reading) { ['long break', now + 900 - (min * 60), 1] }

            it("fills #{cells}") { expect(shown).to eq("🍏 #{cells}") }
          end
        end
      end

      describe 'a work session' do
        [
          [0, '░░░░░░░░░'],
          [8, '███░░░░░░'],
          [16, '██████░░░'],
          [24, '█████████']
        ].each do |min, cells|
          context "after #{min} minutes" do
            let(:reading) { ['default', now + 1500 - (min * 60), 1] }

            it("fills #{cells}") { expect(shown).to eq("🍅 #{cells}") }
          end
        end
      end

      describe 'a break' do
        [
          [0, '░░░░░░░░░'],
          [1, '██░░░░░░░'],
          [2, '████░░░░░'],
          [4, '███████░░']
        ].each do |min, cells|
          context "after #{min} minutes" do
            let(:reading) { ['break', now + 300 - (min * 60), 1] }

            it("fills #{cells}") { expect(shown).to eq("🍏 #{cells}") }
          end
        end
      end

      describe 'defaults' do
        context 'without a state' do
          let(:built) { strip(described_class.new.to_s) }

          before { stub(Pomo::State).new { state } }

          it('reads the state it builds') { expect(built).to eq('🍅 ░░░░░░░░░') }
        end

        context 'without a clock' do
          let(:reading) { ['default', now - 100, 1] }
          let(:unclocked) { described_class.new(state: state) }

          it('takes the time from the clock') do
            expect(unclocked.to_s).to be_nil
          end
        end
      end

      describe 'a render' do
        let(:reading) { ['default', now + 1020, 1] }
        let(:red) { "\e[31m🍅 ███░░░░░░\e[0m" }

        before { mock(Clock).now { Time.at(now) } }

        it('reads the clock once') { expect(sut.to_s).to eq(red) }
      end
    end
  end
end
