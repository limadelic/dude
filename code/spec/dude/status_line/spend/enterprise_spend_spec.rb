require_relative '../../../spec_helper'
require 'dude/status_line/spend/enterprise_spend'

describe Dude::StatusLine::Spend::EnterpriseSpend do
  include RR::DSL

  before { stub(ENV).[]('TERMINAL_EMULATOR') { nil } }

  let(:sut) do
    described_class.new(
      month, today, clock, calendar, checkpoint, limit, rates: rates
    )
  end
  let(:default_sut) do
    described_class.new(month, today, clock, calendar, checkpoint, limit)
  end
  let(:month) { 60.0 }
  let(:today) { 10.0 }
  let(:limit) { 200.0 }
  let(:now) { Time.new(2026, 6, 15, 12) }
  let(:reset) { Time.new(2026, 7, 1).to_i }
  let(:length) { 2_592_000 }
  let(:clock) { Object.new }
  let(:calendar) { Object.new }
  let(:checkpoint) { Object.new }
  let(:rates) { Object.new }
  let(:locked) do
    { date: '2026-06-15', month_spend_at_day_start: 50.0, days_left: 15 }
  end

  before do
    stub(clock).call { now }
    stub(calendar).call { Date.new(2026, 6, 15) }
  end

  describe '#daily_bar' do
    let(:used) { 100.0 }
    let(:midnight) { Time.new(2026, 6, 16).to_i }
    let(:day) { { resets_at: midnight, window_len: 86_400, clock: clock } }

    before { stub(checkpoint).read { locked } }

    context 'with a day budget' do
      before do
        mock(rates).new(used_pct: used, emoji: '🌞', **day) { '🌞 bar' }
      end

      it('shows the day spend') { expect(sut.daily_bar).to eq('🌞 bar') }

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

      context 'on the last day of the month' do
        let(:today) { 150.0 }

        before { locked[:days_left] = 1 }

        it('shows the day budget') { expect(sut.daily_bar).to eq('🌞 bar') }
      end
    end

    context 'with no day budget' do
      before { dont_allow(rates).new.with_any_args }

      context 'with an infinite limit' do
        let(:limit) { JSON.parse('[1e400]').first }

        it('shows nothing') { expect(sut.daily_bar).to be_nil }
      end

      context 'when the day budget is not locked' do
        let(:locked) { {} }

        it('shows nothing') { expect(sut.daily_bar).to be_nil }

        context 'when 20 is spent in a month of 70' do
          let(:month) { 70.0 }
          let(:today) { 20.0 }

          it('shows nothing') { expect(sut.daily_bar).to be_nil }
        end
      end

      context 'with a lock of an earlier day' do
        let(:old) { { month_spend_at_day_start: 20.0, days_left: 28 } }
        let(:locked) { { date: '2026-06-03', **old } }

        it('shows nothing') { expect(sut.daily_bar).to be_nil }
      end

      context 'with a lock that has no spend at the day start' do
        before { locked.delete(:month_spend_at_day_start) }

        it('shows nothing') { expect(sut.daily_bar).to be_nil }
      end

      [200.0, 210.0].each do |spent|
        context "when #{spent} of the limit is spent at the day start" do
          before { locked[:month_spend_at_day_start] = spent }

          it('shows nothing') { expect(sut.daily_bar).to be_nil }
        end
      end

      context 'when no days are left' do
        before { locked[:days_left] = 0 }

        it('shows nothing') { expect(sut.daily_bar).to be_nil }
      end
    end

    context 'without a limit' do
      before { dont_allow(rates).new.with_any_args }

      [nil, 0].each do |none|
        context "with a limit of #{none.inspect}" do
          let(:limit) { none }

          it('shows dollars') { expect(sut.daily_bar).to eq('🌞 $10.00') }
        end
      end
    end

    context 'when the month rises between two reads' do
      let(:path) { '/home/dude/.claude/status.json' }
      let(:tmp) { path + '.tmp' }
      let(:files) { {} }
      let(:bars) { [50.0, 60.0].map { |month| spend(month).daily_bar } }

      before do
        stub(Dir).home { '/home/dude' }
        stub(File).exist?(path) { files.key?(path) }
        stub(File).read(path) { files[path] }
        stub(File).write(tmp, is_a(String)) { |_, text| files[tmp] = text }
        stub(File).rename(tmp, path) { files[path] = files[tmp] }
      end

      def spend(month)
        described_class.new(
          month, today, clock, calendar, nil, limit, rates: rates
        )
      end

      context 'with no saved lock' do
        before { dont_allow(rates).new.with_any_args }

        it('shows nothing in both') { expect(bars).to eq([nil, nil]) }

        it('saves no lock') { expect { bars }.not_to change(files, :size) }
      end

      context 'with a saved lock' do
        before do
          files[path] = JSON.generate(locked)
          mock(rates).new(used_pct: used, emoji: '🌞', **day) { '🌞 bar' }
            .times(2)
        end

        it('keeps the budget') { expect(bars).to eq(['🌞 bar'] * 2) }
      end
    end
  end

  describe '#monthly_bar' do
    let(:used) { 30.0 }
    let(:span) { { resets_at: reset, window_len: length, clock: clock } }

    context 'with a limit' do
      before do
        mock(rates).new(used_pct: used, emoji: '🌛', **span) { '🌛 bar' }
      end

      it('shows the month spend') { expect(sut.monthly_bar).to eq('🌛 bar') }

      context 'when it is December' do
        let(:now) { Time.new(2026, 12, 15) }
        let(:reset) { Time.new(2027, 1, 1).to_i }
        let(:length) { 2_678_400 }

        it('resets in January') { expect(sut.monthly_bar).to eq('🌛 bar') }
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
    end

    context 'without a limit' do
      before { dont_allow(rates).new.with_any_args }

      [nil, 0].each do |none|
        context "with a limit of #{none.inspect}" do
          let(:limit) { none }

          it('shows dollars') { expect(sut.monthly_bar).to eq('🌛 $60.00') }
        end
      end

      context 'with a negative limit' do
        let(:limit) { -240.0 }

        it('shows dollars') { expect(sut.monthly_bar).to eq('🌛 $60.00') }
      end
    end
  end

  describe 'the real clock and calendar' do
    let(:sut) do
      described_class.new(
        month, today, nil, nil, checkpoint, limit, rates: rates
      )
    end

    let(:real_clock) { satisfy { |c| c.call == now } }
    let(:moon) { sut.monthly_bar }

    before do
      stub(checkpoint).read { locked }
      stub(Time).now.with_no_args { now }
      stub(Date).today.with_no_args { Date.new(2026, 6, 15) }
      locked[:date] = Date.today.to_s
    end

    context 'with the lock of today' do
      before do
        mock(rates).new(
          used_pct: 100.0, resets_at: Time.new(2026, 6, 16).to_i,
          window_len: 86_400, emoji: '🌞', clock: real_clock
        ) { '🌞 bar' }
      end

      it('takes the lock of today') { expect(sut.daily_bar).to eq('🌞 bar') }
    end

    context 'in the month' do
      before do
        mock(rates).new(
          used_pct: 30.0, resets_at: reset, window_len: length,
          emoji: '🌛', clock: real_clock
        ) { '🌛 bar' }
      end

      it('resets on the first of next month') { expect(moon).to eq('🌛 bar') }
    end
  end

  describe 'the default rate' do
    let(:bar) { default_sut.monthly_bar }

    before do
      mock(Dude::StatusLine::RateLimit).new(
        used_pct: 30.0, resets_at: reset, window_len: length,
        emoji: '🌛', clock: clock
      ) { '🌛 bar' }
    end

    it('shows the moon of the default rate') { expect(bar).to eq('🌛 bar') }
  end

  describe 'the whole bar at noon' do
    let(:sut) { default_sut }
    let(:month) { 50.0 }
    let(:limit) { 175.0 }
    let(:paint) { Dude::StatusLine::Format::COLORS }
    let(:green_moon) { "#{paint[:green]}🌛 ███░░░░░░#{paint[:reset]}" }
    let(:red_sun) { "#{paint[:red]}🌞 █████████#{paint[:reset]}" }

    before do
      stub(checkpoint).read { locked }
      locked[:month_spend_at_day_start] = 40.0
    end

    it('is a slow green moon') { expect(sut.monthly_bar).to eq(green_moon) }

    it('is a full red sun') { expect(sut.daily_bar).to eq(red_sun) }

    context 'when the pace of the day is medium' do
      let(:today) { 7.5 }
      let(:yellow_sun) { "#{paint[:yellow]}🌞 ███████░░#{paint[:reset]}" }

      it('is a yellow sun') { expect(sut.daily_bar).to eq(yellow_sun) }
    end

    context 'when the pace of the month is medium' do
      let(:month) { 140.0 }
      let(:yellow_moon) { "#{paint[:yellow]}🌛 ███████░░#{paint[:reset]}" }

      it('is a yellow moon') { expect(sut.monthly_bar).to eq(yellow_moon) }
    end

    context 'with a limit of 250' do
      let(:limit) { 250.0 }
      let(:moon) { "#{paint[:green]}🌛 ██░░░░░░░#{paint[:reset]}" }
      let(:sun) { "#{paint[:green]}🌞 ████░░░░░#{paint[:reset]}" }

      before { locked[:days_left] = 10 }

      it('fills the moon') { expect(sut.monthly_bar).to eq(moon) }

      it('fills the sun') { expect(sut.daily_bar).to eq(sun) }
    end
  end
end
