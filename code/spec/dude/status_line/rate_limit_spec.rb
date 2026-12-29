require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/rate_limit'

module Dude
  module StatusLine
    describe RateLimit do
      before { stub(Env).[]('TERMINAL_EMULATOR') { nil } }
      before { stub(Clock).now { Time.at(now_time) } }

      let(:now_time) { 1781500000 }
      let(:window_len) { 3600 }
      let(:elapsed_pct) { 0 }
      let(:used_pct) { 0 }
      let(:emoji) { '🌞' }
      let(:band) { nil }
      let(:resets_at) do
        now_time + window_len - elapsed_pct * window_len / 100.0
      end
      let(:args) do
        {
          used_pct: used_pct, resets_at: resets_at.to_i,
          window_len: window_len, emoji: emoji
        }
      end
      let(:output) { described_class.new(**args, band: band).to_s }
      let(:bar) { output.gsub(/\e\[[\d;]*m/, '')[/🌞 ([█░]+)/, 1] }
      let(:filled) { bar.count('█') }

      describe '#to_s' do
        describe 'fill percentage' do
          context 'at 0% used' do
            it('shows 0 filled blocks') { expect(filled).to eq 0 }
          end

          context 'at 3% used (small nonzero)' do
            let(:used_pct) { 3 }

            it('shows at least 1 filled block') { expect(filled).to be >= 1 }
          end

          context 'at 50% used' do
            let(:used_pct) { 50 }

            it('shows 4-5 filled blocks') { expect(filled).to be_between(4, 5) }
          end

          context 'at 100% used' do
            let(:used_pct) { 100 }

            it('shows 9 filled blocks') { expect(filled).to eq 9 }
          end

          context 'at 150% used (more than the window)' do
            let(:used_pct) { 150 }
            let(:elapsed_pct) { 20 }
            let(:shown) do
              "#{Format::COLORS[:red]}🌞 █████████#{Format::COLORS[:reset]}"
            end

            it('caps the bar at 9 filled blocks') do
              expect(output).to eq(shown)
            end
          end
        end

        describe 'color by burn rate' do
          context 'at ratio 0.5 (GREEN: used_pct / elapsed_pct <= 1.0)' do
            let(:used_pct) { 10 }
            let(:elapsed_pct) { 50 }
            let(:shown) do
              "#{Format::COLORS[:green]}🌞 █░░░░░░░░#{Format::COLORS[:reset]}"
            end

            it('is green') { expect(output).to eq(shown) }
          end

          context 'at ratio 1.0 (GREEN: boundary)' do
            let(:used_pct) { 50 }
            let(:elapsed_pct) { 50 }
            let(:shown) do
              "#{Format::COLORS[:green]}🌞 █████░░░░#{Format::COLORS[:reset]}"
            end

            it('is green') { expect(output).to eq(shown) }
          end

          context 'at ratio 1.2 (YELLOW: 1.0 < ratio, below 1.5)' do
            let(:used_pct) { 12 }
            let(:elapsed_pct) { 10 }
            let(:shown) do
              "#{Format::COLORS[:yellow]}🌞 █░░░░░░░░#{Format::COLORS[:reset]}"
            end

            it('is yellow') { expect(output).to eq(shown) }
          end

          context 'at ratio 1.5 (YELLOW: 1.0 < ratio <= 2.0)' do
            let(:used_pct) { 30 }
            let(:elapsed_pct) { 20 }
            let(:shown) do
              "#{Format::COLORS[:yellow]}🌞 ███░░░░░░#{Format::COLORS[:reset]}"
            end

            it('is yellow') { expect(output).to eq(shown) }
          end

          context 'at ratio 2.0 (YELLOW: boundary)' do
            let(:used_pct) { 40 }
            let(:elapsed_pct) { 20 }
            let(:shown) do
              "#{Format::COLORS[:yellow]}🌞 ████░░░░░#{Format::COLORS[:reset]}"
            end

            it('is yellow') { expect(output).to eq(shown) }
          end

          context 'at ratio 3.0 (RED: ratio > 2.0)' do
            let(:used_pct) { 60 }
            let(:elapsed_pct) { 20 }
            let(:shown) do
              "#{Format::COLORS[:red]}🌞 █████░░░░#{Format::COLORS[:reset]}"
            end

            it('is red') { expect(output).to eq(shown) }
          end

          context 'at ratio 2.2 (RED: just over 2.0)' do
            let(:used_pct) { 44 }
            let(:elapsed_pct) { 20 }
            let(:shown) do
              "#{Format::COLORS[:red]}🌞 ████░░░░░#{Format::COLORS[:reset]}"
            end

            it('is red') { expect(output).to eq(shown) }
          end

          context 'when no time has elapsed (ratio 0, GREEN)' do
            let(:used_pct) { 50 }
            let(:shown) do
              "#{Format::COLORS[:green]}🌞 █████░░░░#{Format::COLORS[:reset]}"
            end

            it('is green') { expect(output).to eq(shown) }
          end

          context 'past the reset with share at 100 (GREEN)' do
            let(:used_pct) { 100 }
            let(:elapsed_pct) { 200 }
            let(:shown) do
              "#{Format::COLORS[:green]}🌞 █████████#{Format::COLORS[:reset]}"
            end

            it('is green at the clamp edge') { expect(output).to eq(shown) }
          end

          context 'past the reset with share at 101 (YELLOW)' do
            let(:used_pct) { 101 }
            let(:elapsed_pct) { 200 }
            let(:shown) do
              "#{Format::COLORS[:yellow]}🌞 █████████#{Format::COLORS[:reset]}"
            end

            it('is yellow just past the clamp edge') do
              expect(output).to eq(shown)
            end
          end

          context 'in the first 1% of the window (share clamped to 0: GREEN)' do
            let(:used_pct) { 5 }
            let(:elapsed_pct) { 0.5 }
            let(:shown) do
              "#{Format::COLORS[:green]}🌞 █░░░░░░░░#{Format::COLORS[:reset]}"
            end

            it('is green') { expect(output).to eq(shown) }
          end
        end

        describe 'emoji rendering' do
          let(:used_pct) { 25 }
          let(:shown) do
            "#{Format::COLORS[:green]}#{emoji} " \
              "██░░░░░░░#{Format::COLORS[:reset]}"
          end

          context 'with the sun' do
            it('renders the sun') { expect(output).to eq(shown) }
          end

          context 'with the moon for 7-day' do
            let(:window_len) { 604_800 }
            let(:emoji) { '🌛' }

            it('renders the moon') { expect(output).to eq(shown) }
          end
        end

        describe 'band background' do
          let(:used_pct) { 25 }
          let(:fill) do
            "#{Format::COLORS[:green]}██░░░░░░░#{Format::COLORS[:reset]}"
          end

          context 'with nil band' do
            let(:plain) { described_class.new(**args).to_s }

            it('is identical with nil band') { expect(output).to eq(plain) }
          end

          context 'with :yellow band' do
            let(:band) { :yellow }
            let(:shown) do
              "#{Format::COLORS[:bg_yellow]}🌞 #{Format::COLORS[:reset]}#{fill}"
            end

            it('wraps the emoji in yellow') { expect(output).to eq(shown) }
          end

          context 'with :red band' do
            let(:band) { :red }
            let(:shown) do
              "#{Format::COLORS[:bg_red]}🌞 #{Format::COLORS[:reset]}#{fill}"
            end

            it('wraps the emoji in red') { expect(output).to eq(shown) }
          end
        end
      end
    end
  end
end
