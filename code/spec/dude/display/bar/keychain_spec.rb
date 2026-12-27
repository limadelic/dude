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
    described_class.new(session, nil, 0, 0, {}, account:, spend: spend_class)
  end

  describe 'with an enterprise account' do
    before do
      stub(account).subscription? { false }
      stub(spend_class).new { provider }
    end

    context 'with a spend' do
      before do
        stub(provider).get { spend }
        stub(spend).daily_bar { '🌞 $0.00' }
        stub(spend).monthly_bar { '🌛 $12.50' }
      end

      it('shows the day and the month of the spend') do
        expect(builder.build(['usage'])).to eq ['🌞 $0.00', '🌛 $12.50']
      end
    end

    context 'with no spend' do
      before { stub(provider).get { nil } }

      it('shows no bar') { expect(builder.build(['usage']).compact).to eq [] }

      it('shows the other pieces alone') do
        expect(builder.build(%w[context usage]).compact.size).to eq 1
      end
    end
  end

  describe 'with a subscription' do
    before do
      stub(account).subscription? { true }
      dont_allow(spend_class).new
    end

    it('never asks for the spend') do
      expect(builder.build(['usage']).compact.size).to eq 2
    end
  end
end

describe Dude::StatusLine::Spend::EnterpriseSpendProvider do
  include RR::DSL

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

    it('shows the saved spend') { expect(sut.get).not_to be_nil }
  end

  describe 'under DUDE_NO_KEYCHAIN' do
    let(:env) { { 'DUDE_NO_KEYCHAIN' => '1' } }

    before do
      stub(cache).saved { saved }
      stub(checkpoint).read { day }
      dont_allow(checkpoint).write
      dont_allow(token).fetch
      dont_allow(client).new
    end

    it('shows the saved spend as the day and the month') do
      expect(bars).to eq ['🌞 $0.00', '🌛 $12.50']
    end

    {
      'with no cache' => nil,
      'with a cache of no spend' => { spend: nil, limit: nil }
    }.each do |name, usage|
      context name do
        let(:saved) { usage }

        it('has no spend') { expect(sut.get).to be_nil }
      end
    end

    context 'with a checkpoint that raises' do
      let(:day) { raise NoMethodError }

      it('has no spend') { expect(sut.get).to be_nil }
    end

    context 'with a limit' do
      let(:saved) { { spend: 12.5, limit: 100 } }

      {
        'with no status' => {},
        'with a status of yesterday' => {
          spent: 5, date: (Date.today - 1).to_s,
          month_spend_at_day_start: 5, days_left: 10
        }
      }.each do |name, status|
        context name do
          let(:day) { status }

          it('shows the sun at 0 and the moon') do
            expect(bars).to eq ["🌞 #{'░' * 9}", "🌛 █#{'░' * 8}"]
          end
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
    let(:written) { [] }

    before do
      mock(token).fetch { 'abc' }
      stub(cache).fetch { { spend: nil, limit: nil } }
      stub(checkpoint).read { day }
      stub(checkpoint).write { |**saved| written << saved }
      sut.get
    end

    it('has no spend') { expect(sut.get).to be_nil }

    it('saves nothing') { expect(written).to eq [] }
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
