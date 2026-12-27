require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/runner'

describe Dude::StatusLine::Runner do
  include RR::DSL

  let(:bars) { Object.new }
  let(:bar) { Object.new }
  let(:sun) { Object.new }
  let(:week) { Object.new }
  let(:cache) { Object.new }
  let(:checkpoint) { Object.new }
  let(:enterprise) { Object.new }
  let(:input) { '{}' }
  let(:spend) { Dude::StatusLine::Spend }
  let(:daily) { '🌞 enterprise_daily' }
  let(:monthly) { '🌛 enterprise_monthly' }
  let(:output) { capture_output { sut.run } }
  let(:sut) { described_class.new(input, bars:, bar:) }

  before do
    stub(bar).enabled { %w[usage] }
    stub(bars).read(anything) { nil }
    stub(bars).save(anything, anything, anything, anything, models: anything) do
      nil
    end
    stub(Dude::StatusLine::Bands::SunBand).new(anything) { sun }
    stub(Dude::StatusLine::Bands::WeekBand).new(anything) { week }
    stub(sun).call { nil }
    stub(sun).list_data { nil }
    stub(week).call { nil }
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

    before { dont_allow(spend::EnterpriseSpendProvider).new }

    it('shows the sun bar') { expect(output).to include('🌞') }
    it('shows the moon bar') { expect(output).to include('🌛') }
  end

  context 'without rate limits and with a token' do
    before do
      mock(spend::AnthropicToken).fetch { 'test_token' }.times(1)
      stub(spend::SpendCache).new { cache }
      stub(cache).fetch { { spend: 100.5, limit: nil } }
      stub(spend::AnthropicSpendClient).new(anything) { Object.new }
      stub(spend::DailyCheckpoint).new { checkpoint }
      stub(checkpoint).read do
        {
          spent: 50.0, date: Date.today.to_s, month_spend_at_day_start: 100.5,
          days_left: 15
        }
      end
      stub(checkpoint).write(anything) { nil }
      stub(spend::EnterpriseSpend).new(*([anything] * 6)) { enterprise }
      stub(enterprise).daily_bar { daily }
      stub(enterprise).monthly_bar { monthly }
    end

    it('shows the daily spend bar') { expect(output).to include(daily) }
    it('shows the monthly spend bar') { expect(output).to include(monthly) }
  end

  context 'without rate limits and with an empty token' do
    before do
      stub(spend::AnthropicToken).fetch { '' }
      mock(spend::AnthropicSpendClient).new(anything).times(0)
    end

    it('shows no daily spend bar') { expect(output).not_to include(daily) }
    it('shows no sun') { expect(output).not_to include('🌞') }
  end

  context 'with a usage call that has no value' do
    before do
      stub(spend::AnthropicToken).fetch { 'test_token' }
      stub(spend::SpendCache).new { cache }
      stub(cache).fetch { { spend: nil, limit: nil } }
      stub(spend::DailyCheckpoint).new { checkpoint }
      stub(checkpoint).read { {} }
      dont_allow(checkpoint).write
    end

    it('shows no sun') { expect(output).not_to include('🌞') }
    it('shows no moon') { expect(output).not_to include('🌛') }
    it('shows no error') { expect(output).not_to include('ERROR') }
  end

  context 'with a legacy checkpoint without lock fields on the same day' do
    let(:today) { Date.today.to_s }

    before do
      mock(spend::AnthropicToken).fetch { 'test_token' }.times(1)
      stub(spend::SpendCache).new { cache }
      stub(cache).fetch { { spend: 100.5, limit: nil } }
      stub(spend::AnthropicSpendClient).new(anything) { Object.new }
      stub(spend::DailyCheckpoint).new { checkpoint }
      stub(checkpoint).read { { spent: 0, date: today } }
      mock(checkpoint).write(
        spent: 100.5, date: today, month_spend_at_day_start: 100.5,
        days_left: anything
      ) { nil }
      stub(spend::EnterpriseSpend).new(*([anything] * 6)) { enterprise }
      stub(enterprise).daily_bar { daily }
      stub(enterprise).monthly_bar { monthly }
    end

    it('shows the daily spend bar') { expect(output).to include(daily) }
  end
end
