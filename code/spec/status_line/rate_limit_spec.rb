require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/rate_limit'

describe Dude::StatusLine::RateLimit do
  include RR::DSL

  before { stub(ENV).[]('TERMINAL_EMULATOR') { nil } }
  before { stub(Time).now { Time.at(now_time) } }

  let(:now_time) { 1781500000 }
  let(:window_len) { 3600 }
  let(:elapsed_pct) { 0 }
  let(:used_pct) { 0 }
  let(:emoji) { '🌞' }
  let(:band) { nil }
  let(:resets_at) { now_time + window_len - elapsed_pct * window_len / 100.0 }
  let(:args) do
    {
      used_pct: used_pct, resets_at: resets_at.to_i,
      window_len: window_len, emoji: emoji
    }
  end
  let(:output) { described_class.new(**args, band: band).to_s }
  let(:bar) { output.gsub(/\e\[[\d;]*m/, '')[/🌞 ([█░]+)/, 1] }

  describe '#to_s' do
    describe 'fill percentage' do
      context 'at 0% used' do
        it('shows 0 filled blocks') { expect(bar.count('█')).to eq 0 }
      end

      context 'at 3% used (small nonzero)' do
        let(:used_pct) { 3 }

        it 'shows at least 1 filled block' do
          expect(bar.count('█')).to be >= 1
        end
      end

      context 'at 50% used' do
        let(:used_pct) { 50 }

        it 'shows 4-5 filled blocks' do
          expect(bar.count('█')).to be_between(4, 5)
        end
      end

      context 'at 100% used' do
        let(:used_pct) { 100 }

        it('shows 9 filled blocks') { expect(bar.count('█')).to eq 9 }
      end

      context 'at 150% used (more than the window)' do
        let(:used_pct) { 150 }
        let(:elapsed_pct) { 20 }

        it('caps the bar at 9 filled blocks') do
          expect(output).to eq("\e[31m🌞 █████████\e[0m")
        end
      end
    end

    describe 'color by burn rate' do
      context 'at ratio 0.5 (GREEN: used_pct / elapsed_pct <= 1.0)' do
        let(:used_pct) { 10 }
        let(:elapsed_pct) { 50 }

        it('is green') { expect(output).to include("\e[32m") }
      end

      context 'at ratio 1.0 (GREEN: boundary)' do
        let(:used_pct) { 50 }
        let(:elapsed_pct) { 50 }

        it('is green') { expect(output).to include("\e[32m") }
      end

      context 'at ratio 1.2 (YELLOW: 1.0 < ratio, below 1.5)' do
        let(:used_pct) { 12 }
        let(:elapsed_pct) { 10 }
        let(:shown) { "\e[38;5;226m🌞 █░░░░░░░░\e[0m" }

        it('is yellow') { expect(output).to eq(shown) }
      end

      context 'at ratio 1.5 (YELLOW: 1.0 < ratio <= 2.0)' do
        let(:used_pct) { 30 }
        let(:elapsed_pct) { 20 }

        it('is yellow') { expect(output).to include("\e[38;5;226m") }
      end

      context 'at ratio 2.0 (YELLOW: boundary)' do
        let(:used_pct) { 40 }
        let(:elapsed_pct) { 20 }

        it('is yellow') { expect(output).to include("\e[38;5;226m") }
      end

      context 'at ratio 3.0 (RED: ratio > 2.0)' do
        let(:used_pct) { 60 }
        let(:elapsed_pct) { 20 }

        it('is red') { expect(output).to include("\e[31m") }
      end

      context 'at ratio 2.2 (RED: just over 2.0)' do
        let(:used_pct) { 44 }
        let(:elapsed_pct) { 20 }

        it('is red') { expect(output).to eq("\e[31m🌞 ████░░░░░\e[0m") }
      end

      context 'when no time has elapsed (ratio 0, GREEN)' do
        let(:used_pct) { 50 }

        it('is green') { expect(output).to include("\e[32m") }
      end

      context 'past the reset (elapsed clamped to 100: YELLOW)' do
        let(:used_pct) { 150 }
        let(:elapsed_pct) { 200 }

        it('is yellow') { expect(output).to eq("\e[38;5;226m🌞 █████████\e[0m") }
      end

      context 'in the first 1% of the window (share clamped to 0: GREEN)' do
        let(:used_pct) { 5 }
        let(:elapsed_pct) { 0.5 }

        it('is green') { expect(output).to eq("\e[32m🌞 █░░░░░░░░\e[0m") }
      end
    end

    describe 'emoji rendering' do
      context 'with the sun' do
        let(:used_pct) { 25 }

        it('includes the sun') { expect(output).to include('🌞') }
      end

      context 'with the moon for 7-day' do
        let(:used_pct) { 25 }
        let(:window_len) { 604_800 }
        let(:emoji) { '🌛' }

        it('includes the moon') { expect(output).to include('🌛') }
      end
    end

    describe 'band background' do
      let(:used_pct) { 25 }

      context 'with nil band' do
        it 'is identical to no band argument' do
          expect(output).to eq described_class.new(**args).to_s
        end
      end

      context 'with :yellow band' do
        let(:band) { :yellow }

        it 'wraps the emoji with yellow background' do
          expect(output).to include("\033[48;5;226m🌞 \033[0m")
        end
      end

      context 'with :red band' do
        let(:band) { :red }

        it 'wraps the emoji with red background' do
          expect(output).to include("\033[41m🌞 \033[0m")
        end
      end
    end
  end
end
