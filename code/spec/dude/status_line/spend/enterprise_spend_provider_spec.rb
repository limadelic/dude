require_relative '../../../spec_helper'
require 'dude/status_line/spend/enterprise_spend_provider'

describe Dude::StatusLine::Spend::EnterpriseSpendProvider do
  include RR::DSL

  let(:checkpoint) { Object.new }
  let(:sut) { described_class.new(checkpoint:) }

  describe '#spent_today' do
    let(:spent) { sut.send(:spent_today, 50.0, checkpoint) }

    before do
      stub(checkpoint).read.with_no_args { { spent: 40.0, date: '2026-06-15' } }
    end

    it('is the month spend minus the day start') { expect(spent).to eq 10.0 }
  end

  describe '#fetch_usage' do
    let(:cache) { Object.new }
    let(:client) { Object.new }
    let(:client_class) { Dude::StatusLine::Spend::AnthropicSpendClient }
    let(:usage) { { spend: 40.0, limit: 200.0 } }
    let(:sut) { described_class.new(cache:, checkpoint:) }
    let(:fetched) { sut.send(:fetch_usage, 'test_token') }

    before do
      stub(cache).fetch.with_no_args { |&block| block.call }
      mock(client_class).new('test_token') { client }
      stub(client).fetch.with_no_args { usage }
    end

    it('builds the client with the token only') { expect(fetched).to eq usage }
  end

  describe '#get' do
    let(:cache) { Object.new }
    let(:env) { { 'DUDE_NO_KEYCHAIN' => '1' } }
    let(:sut) { described_class.new(env:, cache:, checkpoint:) }
    let(:bar) { sut.get.monthly_bar }

    before do
      stub(checkpoint).read.with_no_args { {} }
      dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch
      mock(cache).saved.with_no_args { { spend: 40.0, limit: nil } }
    end

    it('reads the saved spend with no token') { expect(bar).to eq '🌛 $40.00' }

    context 'with no cache given' do
      let(:sut) { described_class.new(env:, checkpoint:) }

      before do
        mock(Dude::StatusLine::Spend::SpendCache).new.with_no_args { cache }
      end

      it('gets the spend from its cache') { expect(bar).to eq '🌛 $40.00' }
    end

    context 'with no checkpoint given' do
      let(:sut) { described_class.new(env:, cache:) }

      before do
        mock(Dude::StatusLine::Spend::DailyCheckpoint).new.with_no_args do
          checkpoint
        end
      end

      it('gets the spend from its checkpoint') { expect(bar).to eq '🌛 $40.00' }
    end
  end

  describe 'with the real env' do
    let(:cache) { Object.new }
    let(:sut) { described_class.new(cache:, checkpoint:) }
    let(:bar) { sut.get.monthly_bar }

    before do
      mock(ENV).key?('DUDE_NO_KEYCHAIN') { true }
      mock(cache).saved.with_no_args { { spend: 40.0, limit: nil } }
      stub(checkpoint).read.with_no_args { {} }
      dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch
    end

    it('reads the saved spend from ENV') { expect(bar).to eq '🌛 $40.00' }
  end

  describe 'with a spend for the day' do
    let(:cache) { Object.new }
    let(:env) { {} }
    let(:colors) { Dude::StatusLine::Format::COLORS }
    let(:usage) { { spend: 40.0, limit: nil } }
    let(:sut) { described_class.new(env:, cache:, checkpoint:) }
    let(:day) do
      {
        spent: 30.0, date: '2026-06-15',
        month_spend_at_day_start: 30.0, days_left: 16
      }
    end
    let(:day_start) do
      {
        spent: 40.0, date: '2026-06-15',
        month_spend_at_day_start: 40.0, days_left: 16
      }
    end

    before do
      stub(Date).today.with_no_args { Date.new(2026, 6, 15) }
      stub(Dude::StatusLine::Spend::AnthropicToken).fetch.with_no_args do
        'test_token'
      end
      stub(cache).fetch.with_no_args { usage }
      stub(checkpoint).read.with_no_args { day }
    end

    context 'with a checkpoint of today' do
      let(:write) { received(checkpoint).write(**day_start).times(0) }

      before do
        stub(checkpoint).write(**day_start)
        sut.get
      end

      it('writes no checkpoint') { write.call }
    end

    {
      'of another day' => {
        spent: 30.0, date: '2026-06-14',
        month_spend_at_day_start: 30.0, days_left: 16
      },
      'with no month start' => {
        spent: 30.0, date: '2026-06-15', days_left: 16
      },
      'with no days left' => {
        spent: 30.0, date: '2026-06-15', month_spend_at_day_start: 30.0
      },
      'with no checkpoint yet' => {}
    }.each do |name, stale|
      context name do
        let(:day) { stale }

        before { mock(checkpoint).write(**day_start) }

        it('saves the day start') { sut.get }
      end
    end

    context 'with a limit' do
      let(:usage) { { spend: 40.0, limit: 200.0 } }
      let(:expected) { "#{colors[:yellow]}🌞 ████████░#{colors[:reset]}" }

      before do
        stub(ENV).[]('TERMINAL_EMULATOR') { nil }
        stub(Time).now.with_no_args { Time.new(2026, 6, 15, 12) }
      end

      let(:bar) { sut.get.daily_bar }

      it('shows the day against the limit') { expect(bar).to eq expected }
    end
  end
end
