require_relative '../../../spec_helper'
require 'dude/status_line/spend/enterprise_spend_provider'

describe Dude::StatusLine::Spend::EnterpriseSpendProvider do
  include RR::DSL

  let(:checkpoint) { Object.new }
  let(:sut) { described_class.new(checkpoint:) }

  describe '#spent_today' do
    let(:spent) { sut.send(:spent_today, 50.0, checkpoint) }

    before { stub(checkpoint).read { { spent: 40.0, date: '2026-06-15' } } }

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
      stub(checkpoint).read { {} }
      dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch
      mock(cache).saved { { spend: 40.0, limit: nil } }
    end

    it('reads the saved spend with no token') { expect(bar).to eq '🌛 $40.00' }

    context 'with no cache given' do
      let(:sut) { described_class.new(env:, checkpoint:) }

      before { mock(Dude::StatusLine::Spend::SpendCache).new { cache } }

      it('gets the spend from its cache') { expect(bar).to eq '🌛 $40.00' }
    end

    context 'with no checkpoint given' do
      let(:sut) { described_class.new(env:, cache:) }

      before do
        mock(Dude::StatusLine::Spend::DailyCheckpoint).new { checkpoint }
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
      mock(cache).saved { { spend: 40.0, limit: nil } }
      stub(checkpoint).read { {} }
      dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch
    end

    it('reads the saved spend from ENV') { expect(bar).to eq '🌛 $40.00' }
  end

  describe 'with a usage that has no spend' do
    let(:cache) { Object.new }
    let(:env) { {} }
    let(:sut) { described_class.new(env:, cache:, checkpoint:) }
    let(:write) do
      received(checkpoint).write(
        spent: nil, date: '2026-06-15',
        month_spend_at_day_start: nil, days_left: 16
      ).times(0)
    end

    before do
      stub(Date).today { Date.new(2026, 6, 15) }
      stub(Dude::StatusLine::Spend::AnthropicToken).fetch { 'test_token' }
      stub(cache).fetch { { spend: nil, limit: nil } }
      stub(checkpoint).read { {} }
      stub(checkpoint).write
      sut.get
    end

    it('answers nil') { expect(sut.get).to be_nil }

    it('writes no checkpoint') { write.call }
  end
end
