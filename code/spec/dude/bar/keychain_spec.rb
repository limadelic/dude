require_relative '../../spec_helper'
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
    let(:office_mark) { described_class::ENTERPRISE_MARK }

    before do
      stub(account).subscription?.with_no_args { false }
      stub(account).enterprise?.with_no_args { true }
      stub(spend_class).new.with_no_args { provider }
    end

    context 'with a spend' do
      let(:bars) { ['🌞 $0.00', '🌛 $12.50'] }
      let(:shown) { [office_mark, *bars] }

      before do
        stub(provider).get.with_no_args { spend }
        stub(spend).daily_bar.with_no_args { '🌞 $0.00' }
        stub(spend).monthly_bar.with_no_args { '🌛 $12.50' }
      end

      it('shows the mark, day and month') { expect(usage).to eq shown }
    end

    context 'with no spend' do
      let(:other) { builder.build(%w[context usage]) }
      let(:pieces) { [brain, office_mark, nil, nil] }
      let(:colors) { Dude::StatusLine::Format::COLORS }
      let(:brain) do
        "#{colors[:green]}#{Dude::StatusLine::Context::EMOJI} " \
          "░░░░░░░░░#{colors[:reset]}"
      end

      before do
        stub(provider).get.with_no_args { nil }
        stub(env).[]('TERMINAL_EMULATOR') { nil }
      end

      it('shows only the mark') { expect(usage).to eq [office_mark, nil, nil] }

      it('shows the other pieces') { expect(other).to eq pieces }
    end
  end

  describe 'with a subscription' do
    before do
      stub(account).subscription?.with_no_args { true }
      stub(account).enterprise?.with_no_args { false }
      dont_allow(spend_class).new.with_no_args
    end

    it('never asks for the spend') { usage }
  end
end

describe Dude::StatusLine::Spend::EnterpriseSpendProvider do
  include RR::DSL

  before do
    stub(env).[]('TERMINAL_EMULATOR') { nil }
    stub(Date).today.with_no_args { Date.new(2026, 6, 15) }
  end

  let(:env_vars) { {} }
  let(:cache) { Object.new }
  let(:checkpoint) { Object.new }
  let(:day) { {} }
  let(:saved) { { spend: 12.5, limit: nil } }
  let(:saved_day) do
    {
      spent: 12.5, date: '2026-06-15', month_spend_at_day_start: 12.5,
      days_left: 16
    }
  end
  let(:sut) { described_class.new(env: env_vars, cache:, checkpoint:) }
  let(:token) { Dude::StatusLine::Spend::AnthropicToken }
  let(:client) { Dude::StatusLine::Spend::AnthropicSpendClient }

  def bars
    [sut.get.daily_bar, sut.get.monthly_bar]
  end

  describe 'under DUDE_NO_KEYCHAIN' do
    let(:env_vars) { { 'DUDE_NO_KEYCHAIN' => '1' } }
    let(:expected) { ['🌞 $0.00', '🌛 $12.50'] }

    before do
      stub(cache).saved.with_no_args { saved }
      stub(checkpoint).read.with_no_args { day }
      stub(checkpoint).write
      dont_allow(token).fetch.with_no_args
      dont_allow(client).new('abc')
    end

    let(:no_write) { received(checkpoint).write.with_any_args.times(0) }

    it('shows the saved day and month') { expect(bars).to eq expected }

    it('writes no checkpoint') { bars.then { no_write.call } }

    {
      'with no cache' => nil,
      'with a cache of no spend' => { spend: nil, limit: nil }
    }.each do |name, saved_cache|
      context name do
        let(:saved) { saved_cache }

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
      let(:day) { raise JSON::ParserError }

      it('has no spend') { expect(sut.get).to be_nil }
    end

    context 'with a limit' do
      let(:colors) { Dude::StatusLine::Format::COLORS }
      let(:saved) { { spend: 12.5, limit: 100 } }
      let(:expected) do
        [
          "#{colors[:green]}🌞 #{'░' * 9}#{colors[:reset]}",
          "#{colors[:red]}🌛 █#{'░' * 8}#{colors[:reset]}"
        ]
      end

      before { stub(Time).now.with_no_args { Time.new(2026, 6, 2, 12) } }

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

  describe 'with a fetch that has no spend' do
    before do
      mock(token).fetch.with_no_args { 'abc' }
      stub(cache).fetch.with_no_args { { spend: nil, limit: nil } }
      stub(checkpoint).read.with_no_args { day }
      stub(checkpoint).write
      sut.get
    end

    let(:no_write) { received(checkpoint).write.with_any_args.times(0) }

    it('saves nothing') { no_write.call }
  end

  describe 'with a checkpoint that cannot write' do
    before do
      mock(token).fetch.with_no_args { 'abc' }
      stub(cache).fetch.with_no_args { { spend: 12.5, limit: nil } }
      stub(checkpoint).read.with_no_args { day }
      stub(checkpoint).write(**saved_day) { raise Errno::ENOSPC }
    end

    it('still shows the month spend') { expect(bars.last).to eq '🌛 $12.50' }
  end

  describe 'with a token and a client with no spend' do
    let(:usage_client) { Object.new }

    before do
      mock(token).fetch.with_no_args { 'abc' }
      stub(cache).fetch.with_no_args do |&block|
        block.call || { spend: nil, limit: nil }
      end
      stub(checkpoint).read.with_no_args { day }
      mock(client).new('abc') { usage_client }
      stub(usage_client).fetch.with_no_args { nil }
    end

    it('answers no spend from the client') { expect(sut.get).to be_nil }
  end
end
