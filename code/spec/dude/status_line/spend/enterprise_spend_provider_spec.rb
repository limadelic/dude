require_relative '../../../spec_helper'
require 'dude/status_line/spend/enterprise_spend_provider'

describe Dude::StatusLine::Spend::EnterpriseSpendProvider do
  include RR::DSL

  let(:checkpoint) { Object.new }
  let(:sut) { described_class.new(checkpoint:) }

  describe '#spent_today' do
    let(:spent) { sut.send(:spent_today, 50.0) }

    before { stub(checkpoint).read { { spent: 40.0, date: '2026-06-15' } } }

    it('is the month spend minus the day start') { expect(spent).to eq 10.0 }
  end

  describe '#get' do
    let(:cache) { Object.new }
    let(:env) { { 'DUDE_NO_KEYCHAIN' => '1' } }
    let(:sut) { described_class.new(env:, cache:, checkpoint:) }

    before do
      stub(checkpoint).read { {} }
      dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch
      mock(cache).saved { { spend: 40.0, limit: 200.0 } }
    end

    it('reads the saved spend with no token') { expect(sut.get).not_to be_nil }
  end
end
