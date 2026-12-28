require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/runner'

module Dude
  module StatusLine
    describe Runner do
      let(:bars) { Object.new }
      let(:bar) { Object.new }
      let(:sun_band) { Object.new }
      let(:sun_class) { Object.new }
      let(:week) { Object.new }
      let(:week_class) { Object.new }
      let(:cache) { Object.new }
      let(:cache_class) { Object.new }
      let(:checkpoint) { Object.new }
      let(:check_class) { Object.new }
      let(:enterprise) { Object.new }
      let(:spend_class) { Object.new }
      let(:input) { '{}' }
      let(:today) { Date.new(2026, 6, 15) }
      let(:memory) { Object.new }
      let(:memory_class) { Object.new }
      let(:client) { Object.new }
      let(:client_class) { Object.new }
      let(:token) { Object.new }
      let(:provider) { Object.new }
      let(:both) { "#{daily} #{monthly}\n" }
      let(:daily) { '🌞 enterprise_daily' }
      let(:monthly) { '🌛 enterprise_monthly' }
      let(:output) { screen_of { sut.run } }
      let(:sut) { described_class.new(input, bars:, bar:) }

      before do
        stub(Env).[]('CLAUDE_CODE_AUTO_COMPACT_WINDOW') { nil }
        stub(Env).[]('TERMINAL_EMULATOR') { nil }
        stub(Env).key?('DUDE_NO_KEYCHAIN') { false }
        stub(Clock).today.with_no_args { today }
        stub(bar).enabled.with_no_args { %w[usage] }
        stub(bars).read(nil) { nil }
        stub(bars).save(
          JSON.parse(input), input, nil, { 'floor' => 0 }, models: {}
        ) { nil }
        stub(Bands).sun_band { sun_class }
        stub(sun_class).new(JSON.parse(input)) { sun_band }
        stub(Bands).week_band { week_class }
        stub(week_class).new(JSON.parse(input)) { week }
        stub(sun_band).call.with_no_args { nil }
        stub(sun_band).list_data.with_no_args { nil }
        stub(week).call.with_no_args { nil }
      end

      context 'with rate limits' do
        let(:input) do
          JSON.generate(
            'rate_limits' => {
              'five_hour' => {
                'used_percentage' => 25,
                'resets_at' => 1000000
              },
              'seven_day' => { 'used_percentage' => 15, 'resets_at' => 2000000 }
            }
          )
        end

        before do
          stub(Spend).enterprise { provider }
          dont_allow(provider).new.with_no_args
        end

        let(:sun) do
          "#{Format::COLORS[:green]}🌞 ██░░░░░░░#{Format::COLORS[:reset]}"
        end
        let(:moon) do
          "#{Format::COLORS[:green]}🌛 █░░░░░░░░#{Format::COLORS[:reset]}"
        end
        let(:shown) { "#{sun} #{moon}\n" }

        it('shows the sun and moon bars') { expect(output).to eq(shown) }
      end

      context 'without rate limits and with a token' do
        before do
          stub(Spend).token { token }
          mock(token).fetch.with_no_args { 'test_token' }.times(1)
          stub(Spend).cache { cache_class }
          stub(cache_class).new.with_no_args { cache }
          stub(cache).fetch.with_no_args { |&stale| stale.call }
          stub(Spend).client { client_class }
          stub(client_class).new('test_token') { client }
          stub(client).fetch.with_no_args { { spend: 100.5, limit: nil } }
          stub(Spend).checkpoint { check_class }
          stub(check_class).new.with_no_args { checkpoint }
          stub(checkpoint).read.with_no_args { locked }
          stub(Spend).memory { memory_class }
          stub(memory_class).new(locked) { memory }
          stub(memory).read.with_no_args { locked }
          stub(Spend).figures { spend_class }
          stub(spend_class).new(100.5, 50.5, memory, nil) do
            enterprise
          end
          stub(enterprise).daily_bar.with_no_args { daily }
          stub(enterprise).monthly_bar.with_no_args { monthly }
        end

        let(:locked) do
          {
            spent: 50.0, date: today.to_s, month_spend_at_day_start: 100.5,
            days_left: 16
          }
        end

        it('shows the daily and monthly spend bars') do
          expect(output).to eq(both)
        end
      end

      context 'without rate limits and with an empty token' do
        before do
          stub(Spend).token { token }
          stub(token).fetch.with_no_args { '' }
          stub(Spend).cache { cache_class }
          stub(cache_class).new.with_no_args { cache }
          stub(cache).fetch.with_no_args { { spend: 100.5, limit: nil } }
          stub(Spend).checkpoint { check_class }
          stub(check_class).new.with_no_args { checkpoint }
          stub(checkpoint).read.with_no_args { {} }
        end

        it('shows no spend bars') { expect(output).to eq("\n") }
      end

      context 'with a usage call that has no value' do
        before do
          stub(Spend).token { token }
          stub(token).fetch.with_no_args { 'test_token' }
          stub(Spend).cache { cache_class }
          stub(cache_class).new.with_no_args { cache }
          stub(cache).fetch.with_no_args { { spend: nil, limit: nil } }
          stub(Spend).checkpoint { check_class }
          stub(check_class).new.with_no_args { checkpoint }
          stub(checkpoint).read.with_no_args { {} }
        end

        it('shows no spend bars and no error') { expect(output).to eq("\n") }
      end

      context 'with a legacy checkpoint without lock fields on the same day' do
        let(:stale) { { spent: 0, date: today.to_s } }
        let(:locked) do
          {
            spent: 100.5, date: today.to_s, month_spend_at_day_start: 100.5,
            days_left: 16
          }
        end

        before do
          stub(Spend).token { token }
          mock(token).fetch.with_no_args { 'test_token' }.times(1)
          stub(Spend).cache { cache_class }
          stub(cache_class).new.with_no_args { cache }
          stub(cache).fetch.with_no_args { |&stale| stale.call }
          stub(Spend).client { client_class }
          stub(client_class).new('test_token') { client }
          stub(client).fetch.with_no_args { { spend: 100.5, limit: nil } }
          stub(Spend).checkpoint { check_class }
          stub(check_class).new.with_no_args { checkpoint }
          stub(checkpoint).read.with_no_args { stale }
          mock(checkpoint).write(**locked) { nil }
          stub(Spend).memory { memory_class }
          stub(memory_class).new(locked) { memory }
          stub(memory).read.with_no_args { locked }
          stub(Spend).figures { spend_class }
          stub(spend_class).new(100.5, 0, memory, nil) do
            enterprise
          end
          stub(enterprise).daily_bar.with_no_args { daily }
          stub(enterprise).monthly_bar.with_no_args { monthly }
        end

        it('shows the daily and monthly spend bars') do
          expect(output).to eq(both)
        end
      end
    end
  end
end
