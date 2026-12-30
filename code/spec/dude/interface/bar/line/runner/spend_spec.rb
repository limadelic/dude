require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/interface/bar/line/runner'

module Dude
  module Interface
    describe Bar::Line::Runner do
      let(:colors) { Bar::Line::Format::COLORS }
      let(:bars) { Object.new }
      let(:bar) { Object.new }
      let(:sun_band) { Object.new }
      let(:week) { Object.new }
      let(:cache) { Object.new }
      let(:checkpoint) { Object.new }
      let(:enterprise) { Object.new }
      let(:input) { '{}' }
      let(:today) { Date.new(2026, 6, 15) }
      let(:memory) { Object.new }
      let(:client) { Object.new }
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
        stub(bar).enabled.with_no_args { %w[sun moon] }
        stub(bars).read(nil) { nil }
        stub(bars).save(
          JSON.parse(input), input, nil, { 'floor' => 0 }, models: {}
        ) { nil }
        stub(Usage::Bands::Sun).new(JSON.parse(input)) { sun_band }
        stub(Usage::Bands::Moon).new(JSON.parse(input)) { week }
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
          stub(Usage::Spend::Provider).new { provider }
          dont_allow(provider).new.with_no_args
        end

        let(:sun) do
          "#{colors[:green]}🌞 ██░░░░░░░#{colors[:reset]}"
        end
        let(:moon) do
          "#{colors[:green]}🌛 █░░░░░░░░#{colors[:reset]}"
        end
        let(:shown) { "#{sun} #{moon}\n" }

        it('shows the sun and moon bars') { expect(output).to eq(shown) }
      end

      context 'without rate limits and with a token' do
        before do
          mock(Usage::Spend::Token).fetch.with_no_args { 'test_token' }
            .times(1)
          stub(Usage::Spend::Cache).new.with_no_args { cache }
          stub(cache).fetch.with_no_args { |&stale| stale.call }
          stub(Usage::Spend::Client).new('test_token') { client }
          stub(client).fetch.with_no_args { { spend: 100.5, limit: nil } }
          stub(Usage::Spend::DailyCheckpoint).new.with_no_args { checkpoint }
          stub(checkpoint).read.with_no_args { locked }
          stub(Usage::Spend::MemoryCheckpoint).new(locked) { memory }
          stub(memory).read.with_no_args { locked }
          stub(Bar::Line::EnterpriseSpend).new(100.5, 50.5, memory, nil) do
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
          stub(Usage::Spend::Token).fetch.with_no_args { '' }
          stub(Usage::Spend::Cache).new.with_no_args { cache }
          stub(cache).fetch.with_no_args { { spend: 100.5, limit: nil } }
          stub(Usage::Spend::DailyCheckpoint).new.with_no_args { checkpoint }
          stub(checkpoint).read.with_no_args { {} }
        end

        it('shows no spend bars') { expect(output).to eq("\n") }
      end

      context 'with a usage call that has no value' do
        before do
          stub(Usage::Spend::Token).fetch.with_no_args { 'test_token' }
          stub(Usage::Spend::Cache).new.with_no_args { cache }
          stub(cache).fetch.with_no_args { { spend: nil, limit: nil } }
          stub(Usage::Spend::DailyCheckpoint).new.with_no_args { checkpoint }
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
          mock(Usage::Spend::Token).fetch.with_no_args { 'test_token' }
            .times(1)
          stub(Usage::Spend::Cache).new.with_no_args { cache }
          stub(cache).fetch.with_no_args { |&stale| stale.call }
          stub(Usage::Spend::Client).new('test_token') { client }
          stub(client).fetch.with_no_args { { spend: 100.5, limit: nil } }
          stub(Usage::Spend::DailyCheckpoint).new.with_no_args { checkpoint }
          stub(checkpoint).read.with_no_args { stale }
          mock(checkpoint).write(**locked) { nil }
          stub(Usage::Spend::MemoryCheckpoint).new(locked) { memory }
          stub(memory).read.with_no_args { locked }
          stub(Bar::Line::EnterpriseSpend).new(100.5, 0, memory, nil) do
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
