require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/section_builder'

describe Dude::StatusLine::SectionBuilder, 'spend' do
  include RR::DSL

  let(:sut) do
    described_class.new(
      session, nil, 0, 0, account: account, sun: sun, week: week, spend: spend
    )
  end
  let(:usage) { sut.build(%w[usage]).compact }
  let(:session) { { 'session_id' => 'sid' } }
  let(:account) { Object.new }
  let(:sun) { Object.new }
  let(:week) { Object.new }
  let(:spend) { Object.new }
  let(:provider) { Object.new }
  let(:bars) { Object.new }

  before do
    stub(account).subscription? { false }
    dont_allow(sun).new(session)
    dont_allow(week).new(session)
    mock(spend).new(session) { provider }
    mock(provider).get { bars }
  end

  context 'with a spend' do
    before do
      stub(bars).daily_bar { '🌞 enterprise_daily' }
      stub(bars).monthly_bar { '🌛 enterprise_monthly' }
    end

    it('has a sun') { expect(usage[0]).to eq('🌞 enterprise_daily') }
    it('has a moon') { expect(usage[1]).to eq('🌛 enterprise_monthly') }
  end

  context 'without a spend' do
    let(:bars) { nil }

    it('has no sun and no moon') { expect(usage).to eq([]) }
  end
end
