require_relative '../../../spec_helper'
require 'dude/status_line/section_builder'
require 'dude/status_line/spend/enterprise_spend_provider'
require 'dude/status_line/spend/anthropic_token'
require 'dude/status_line/spend/anthropic_spend_client'

describe Dude::StatusLine::SectionBuilder do
  include RR::DSL

  let(:session) { {} }
  let(:account) { Object.new }
  let(:provider) { Object.new }
  let(:spend) { Object.new }
  let(:spend_class) { Object.new }
  let(:builder) do
    described_class.new(session, 0, 0, {}, account:, spend: spend_class)
  end
  let(:usage) { builder.build(['usage']) }

  describe 'with an enterprise account' do
    before do
      stub(account).subscription? { false }
      stub(spend_class).new { provider }
    end

    context 'with a spend' do
      let(:bars) { ['🌞 $0.00', '🌛 $12.50'] }

      before do
        stub(provider).get { spend }
        stub(spend).daily_bar { '🌞 $0.00' }
        stub(spend).monthly_bar { '🌛 $12.50' }
      end

      it('shows the day and the month') { expect(usage).to eq bars }
    end

    context 'with no spend' do
      let(:other) { builder.build(%w[context usage]).compact }
      let(:colors) { Dude::StatusLine::Format::COLORS }
      let(:brain) { "#{colors[:green]}🧠 ░░░░░░░░░#{colors[:reset]}" }

      before do
        stub(provider).get { nil }
        stub(ENV).[]('TERMINAL_EMULATOR') { nil }
      end

      it('shows no bar') { expect(usage.compact).to eq [] }

      it('shows the other pieces alone') { expect(other).to eq [brain] }
    end
  end

  describe 'with a subscription' do
    before do
      stub(account).subscription? { true }
      dont_allow(spend_class).new
    end

    it('never asks for the spend') { usage }
  end
end

describe Dude::StatusLine::Spend::EnterpriseSpendProvider do
  include RR::DSL

  before { stub(ENV).[]('TERMINAL_EMULATOR') { nil } }

  let(:env) { {} }
  let(:cache) { Object.new }
  let(:checkpoint) { Object.new }
  let(:day) { {} }
  let(:saved) { { spend: 12.5, limit: nil } }
  let(:sut) { described_class.new(env:, cache:, checkpoint:) }
  let(:token) { Dude::StatusLine::Spend::AnthropicToken }
  let(:client) { Dude::StatusLine::Spend::AnthropicSpendClient }

  def bars
    [sut.get.daily_bar, sut.get.monthly_bar].map do |bar|
      bar.gsub(/\e\[[^m]*m/, '')
    end
  end

  describe 'with DUDE_NO_KEYCHAIN in the process env' do
    let(:sut) { described_class.new(cache:, checkpoint:) }

    before do
      stub(ENV).key?('DUDE_NO_KEYCHAIN') { true }
      stub(cache).saved { saved }
      stub(checkpoint).read { day }
      dont_allow(token).fetch
    end

    it('shows the saved spend') { expect(bars.last).to eq '🌛 $12.50' }
  end

  describe 'under DUDE_NO_KEYCHAIN' do
    let(:env) { { 'DUDE_NO_KEYCHAIN' => '1' } }
    let(:expected) { ['🌞 $0.00', '🌛 $12.50'] }

    before do
      stub(cache).saved { saved }
      stub(checkpoint).read { day }
      dont_allow(checkpoint).write
      dont_allow(token).fetch
      dont_allow(client).new
    end

    it('shows the saved day and month') { expect(bars).to eq expected }

    {
      'with no cache' => nil,
      'with a cache of no spend' => { spend: nil, limit: nil }
    }.each do |name, usage|
      context name do
        let(:saved) { usage }

        it('has no spend') { expect(sut.get).to be_nil }
      end
    end

    context 'with a day that has no spent' do
      let(:day) do
        { date: Date.today.to_s, month_spend_at_day_start: 5, days_left: 10 }
      end

      it('counts the day from zero') { expect(bars.first).to eq '🌞 $12.50' }
    end

    context 'with a checkpoint that raises' do
      let(:day) { raise NoMethodError }

      it('has no spend') { expect(sut.get).to be_nil }
    end

    context 'with a limit' do
      let(:saved) { { spend: 12.5, limit: 100 } }
      let(:expected) { ["🌞 #{'░' * 9}", "🌛 █#{'░' * 8}"] }

      {
        'with no status' => {},
        'with a status of yesterday' => {
          spent: 5, date: (Date.today - 1).to_s,
          month_spend_at_day_start: 5, days_left: 10
        }
      }.each do |name, status|
        context name do
          let(:day) { status }

          it('shows the sun at 0 and the moon') { expect(bars).to eq expected }
        end
      end
    end
  end

  describe 'on a new day' do
    let(:saved_day) do
      {
        spent: 12.5, date: '2026-06-15', month_spend_at_day_start: 12.5,
        days_left: 16
      }
    end

    before do
      stub(Date).today { Date.new(2026, 6, 15) }
      mock(token).fetch { 'abc' }
      stub(cache).fetch { { spend: 12.5, limit: nil } }
      stub(checkpoint).read { day }
      mock(checkpoint).write(**saved_day)
    end

    it('saves the days left of the month') { sut.get }
  end

  describe 'with a fetch that has no spend' do
    before do
      stub(Date).today { Date.new(2026, 6, 15) }
      mock(token).fetch { 'abc' }
      stub(cache).fetch { { spend: nil, limit: nil } }
      stub(checkpoint).read { day }
      stub(checkpoint).write
      sut.get
    end

    let(:write) do
      received(checkpoint).write(
        spent: nil, date: '2026-06-15',
        month_spend_at_day_start: nil, days_left: 16
      ).times(0)
    end

    it('has no spend') { expect(sut.get).to be_nil }

    it('saves nothing') { write.call }
  end

  describe 'with a checkpoint that cannot write' do
    before do
      mock(token).fetch { 'abc' }
      stub(cache).fetch { { spend: 12.5, limit: nil } }
      stub(checkpoint).read { day }
      stub(checkpoint).write { raise Errno::ENOSPC }
    end

    it('still shows the month spend') { expect(bars.last).to eq '🌛 $12.50' }
  end

  describe 'with the default spend cache' do
    let(:env) { { 'DUDE_NO_KEYCHAIN' => '1' } }
    let(:sut) { described_class.new(env:, checkpoint:) }

    before do
      mock(Dude::StatusLine::Spend::SpendCache).new { cache }
      stub(cache).saved { saved }
      stub(checkpoint).read { day }
    end

    it('reads the cached spend') { expect(bars.last).to eq '🌛 $12.50' }
  end

  describe 'with the default daily checkpoint' do
    let(:env) { { 'DUDE_NO_KEYCHAIN' => '1' } }
    let(:sut) { described_class.new(env:, cache:) }

    before do
      mock(Dude::StatusLine::Spend::DailyCheckpoint).new { checkpoint }
      stub(cache).saved { saved }
      stub(checkpoint).read { day }
    end

    it('reads the checkpoint day') { expect(bars.last).to eq '🌛 $12.50' }
  end

  describe 'with a token and no activity url' do
    let(:usage_client) { Object.new }

    before do
      mock(token).fetch { 'abc' }
      stub(cache).fetch { |&block| block.call }
      stub(checkpoint).read { day }
      mock(client).new('abc') { usage_client }
      stub(usage_client).fetch { { spend: nil, limit: nil } }
    end

    it('asks the client with the token') { sut.get }
  end

  describe 'without DUDE_NO_KEYCHAIN' do
    before do
      mock(token).fetch { '' }
      stub(cache).fetch { { spend: 12.5, limit: nil } }
      stub(checkpoint).read { day }
      dont_allow(client).new
    end

    it('stops at an empty token') { expect(sut.get).to be_nil }
  end
end
