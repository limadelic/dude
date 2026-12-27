require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/runner'

describe Dude::StatusLine::Runner do
  include RR::DSL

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
  let(:both) { "#{daily} #{monthly}\n" }
  let(:spend) { Dude::StatusLine::Spend }
  let(:daily) { '🌞 enterprise_daily' }
  let(:monthly) { '🌛 enterprise_monthly' }
  let(:output) { capture_output { sut.run } }
  let(:sut) { described_class.new(input, bars:, bar:) }

  before do
    stub(ENV).[]('CLAUDE_CODE_AUTO_COMPACT_WINDOW') { nil }
    stub(ENV).[]('TERMINAL_EMULATOR') { nil }
    stub(ENV).key?('DUDE_NO_KEYCHAIN') { false }
    stub(Date).today.with_no_args { today }
    stub(bar).enabled.with_no_args { %w[usage] }
    stub(bars).read(nil) { nil }
    stub(bars).save(
      JSON.parse(input), input, nil, { 'floor' => 0 }, models: {}
    ) { nil }
    stub(Dude::StatusLine::Bands::SunBand).new(JSON.parse(input)) { sun_band }
    stub(Dude::StatusLine::Bands::WeekBand).new(JSON.parse(input)) { week }
    stub(sun_band).call.with_no_args { nil }
    stub(sun_band).list_data.with_no_args { nil }
    stub(week).call.with_no_args { nil }
  end

  context 'with rate limits' do
    let(:input) do
      JSON.generate(
        'rate_limits' => {
          'five_hour' => { 'used_percentage' => 25, 'resets_at' => 1000000 },
          'seven_day' => { 'used_percentage' => 15, 'resets_at' => 2000000 }
        }
      )
    end

    before { dont_allow(spend::EnterpriseSpendProvider).new.with_no_args }

    let(:paint) { Dude::StatusLine::Format::COLORS }
    let(:sun) { "#{paint[:green]}🌞 ██░░░░░░░#{paint[:reset]}" }
    let(:moon) { "#{paint[:green]}🌛 █░░░░░░░░#{paint[:reset]}" }
    let(:shown) { "#{sun} #{moon}\n" }

    it('shows the sun and moon bars') { expect(output).to eq(shown) }
  end

  context 'without rate limits and with a token' do
    before do
      mock(spend::AnthropicToken).fetch.with_no_args { 'test_token' }.times(1)
      stub(spend::SpendCache).new.with_no_args { cache }
      stub(cache).fetch.with_no_args { |&stale| stale.call }
      stub(spend::AnthropicSpendClient).new('test_token') { client }
      stub(client).fetch.with_no_args { { spend: 100.5, limit: nil } }
      stub(spend::DailyCheckpoint).new.with_no_args { checkpoint }
      stub(checkpoint).read.with_no_args { locked }
      stub(spend::MemoryCheckpoint).new(locked) { memory }
      stub(memory).read.with_no_args { locked }
      stub(spend::EnterpriseSpend).new(100.5, 50.5, nil, nil, memory, nil) do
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

    it('shows the daily and monthly spend bars') { expect(output).to eq(both) }
  end

  context 'without rate limits and with an empty token' do
    before do
      stub(spend::AnthropicToken).fetch.with_no_args { '' }
      stub(spend::SpendCache).new.with_no_args { cache }
      stub(cache).fetch.with_no_args { { spend: 100.5, limit: nil } }
      stub(spend::DailyCheckpoint).new.with_no_args { checkpoint }
      stub(checkpoint).read.with_no_args { {} }
    end

    it('shows no spend bars') { expect(output).to eq("\n") }
  end

  context 'with a usage call that has no value' do
    before do
      stub(spend::AnthropicToken).fetch.with_no_args { 'test_token' }
      stub(spend::SpendCache).new.with_no_args { cache }
      stub(cache).fetch.with_no_args { { spend: nil, limit: nil } }
      stub(spend::DailyCheckpoint).new.with_no_args { checkpoint }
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
      mock(spend::AnthropicToken).fetch.with_no_args { 'test_token' }.times(1)
      stub(spend::SpendCache).new.with_no_args { cache }
      stub(cache).fetch.with_no_args { |&stale| stale.call }
      stub(spend::AnthropicSpendClient).new('test_token') { client }
      stub(client).fetch.with_no_args { { spend: 100.5, limit: nil } }
      stub(spend::DailyCheckpoint).new.with_no_args { checkpoint }
      stub(checkpoint).read.with_no_args { stale }
      mock(checkpoint).write(**locked) { nil }
      stub(spend::MemoryCheckpoint).new(locked) { memory }
      stub(memory).read.with_no_args { locked }
      stub(spend::EnterpriseSpend).new(100.5, 0, nil, nil, memory, nil) do
        enterprise
      end
      stub(enterprise).daily_bar.with_no_args { daily }
      stub(enterprise).monthly_bar.with_no_args { monthly }
    end

    it('shows the daily and monthly spend bars') { expect(output).to eq(both) }
  end
end
