require_relative '../../../spec_helper'
require 'dude/status_line/spend/enterprise_spend'

describe Dude::StatusLine::Spend::EnterpriseSpend do
  include RR::DSL

  let(:sut) do
    described_class.new(month, today, clock, calendar, checkpoint, limit, rates)
  end
  let(:month) { 60.0 }
  let(:today) { 10.0 }
  let(:limit) { 200.0 }
  let(:clock) { Object.new }
  let(:calendar) { Object.new }
  let(:checkpoint) { Object.new }
  let(:rates) { Object.new }
  let(:locked) do
    { date: '2026-06-15', month_spend_at_day_start: 50.0, days_left: 15 }
  end

  before do
    stub(clock).call { Time.new(2026, 6, 15, 12) }
    stub(calendar).call { Date.new(2026, 6, 15) }
    stub(checkpoint).read { locked }
  end

  describe '#daily_bar' do
    let(:used) { 100.0 }
    let(:midnight) { Time.new(2026, 6, 16).to_i }
    let(:day) { { resets_at: midnight, window_len: 86_400, emoji: '🌞' } }

    before { stub(rates).new(used_pct: used, **day) { '🌞 bar' } }

    it 'shows the day spend as a part of the day budget' do
      expect(sut.daily_bar).to eq('🌞 bar')
    end

    context 'when more is spent in the day' do
      let(:month) { 65.0 }
      let(:today) { 15.0 }
      let(:used) { 150.0 }

      it('keeps the day budget') { expect(sut.daily_bar).to eq('🌞 bar') }
    end

    context 'with another limit' do
      let(:limit) { 350.0 }
      let(:used) { 50.0 }

      it('takes the budget from it') { expect(sut.daily_bar).to eq('🌞 bar') }
    end

    context 'when the day budget is not locked' do
      let(:locked) { {} }

      it('shows nothing') { expect(sut.daily_bar).to be_nil }

      context 'when more is spent in the day' do
        let(:month) { 70.0 }
        let(:today) { 20.0 }

        it('shows nothing') { expect(sut.daily_bar).to be_nil }
      end
    end

    context 'when no days are left' do
      before { locked[:days_left] = 0 }

      it('shows nothing') { expect(sut.daily_bar).to be_nil }
    end

    [nil, 0].each do |none|
      context "with a limit of #{none.inspect}" do
        let(:limit) { none }

        it('shows dollars') { expect(sut.daily_bar).to eq('🌞 $10.00') }
      end
    end
  end

  describe '#monthly_bar' do
    let(:used) { 30.0 }
    let(:july) { Time.new(2026, 7, 1).to_i }
    let(:june) { { resets_at: july, window_len: 2_592_000, emoji: '🌛' } }

    before { stub(rates).new(used_pct: used, **june) { '🌛 bar' } }

    it 'shows the month spend as a part of the limit' do
      expect(sut.monthly_bar).to eq('🌛 bar')
    end

    context 'with the rates of its own' do
      let(:sut) { described_class.new(month, today, clock, nil, nil, limit) }

      it 'fills the moon' do
        expect(sut.monthly_bar).to include('🌛 ███░░░░░░')
      end
    end

    context 'when more of the month is spent' do
      let(:month) { 100.0 }
      let(:used) { 50.0 }

      it('shows a higher part') { expect(sut.monthly_bar).to eq('🌛 bar') }
    end

    context 'with another limit' do
      let(:limit) { 240.0 }
      let(:used) { 25.0 }

      it('shows the part of it') { expect(sut.monthly_bar).to eq('🌛 bar') }
    end

    [nil, 0].each do |none|
      context "with a limit of #{none.inspect}" do
        let(:limit) { none }

        it('shows dollars') { expect(sut.monthly_bar).to eq('🌛 $60.00') }
      end
    end
  end
end
