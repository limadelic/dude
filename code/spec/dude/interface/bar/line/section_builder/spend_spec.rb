require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/interface/bar/line/section_builder'

module Dude
  module Interface
    describe Bar::Line::SectionBuilder, 'spend on an API key account' do
      let(:sut) do
        described_class.new(
          session, nil, 0, {}, account: account, sun: sun, week: week,
          spend: spend
        )
      end
      let(:usage) { sut.build(%w[sun moon]).compact }
      let(:session) { { 'session_id' => 'sid' } }
      let(:account) { Object.new }
      let(:sun) { Object.new }
      let(:week) { Object.new }
      let(:spend) { Object.new }
      let(:provider) { Object.new }
      let(:bars) { Object.new }
      let(:data) { [12.5, 0, nil, nil] }

      before do
        stub(account).subscription?.with_no_args { false }
        stub(account).enterprise?.with_no_args { false }
        dont_allow(sun).new(session)
        dont_allow(week).new(session)
        mock(spend).new.with_no_args { provider }
        mock(provider).get.with_no_args { data }
      end

      context 'with a spend' do
        let(:daily) { 'daily-bar' }
        let(:monthly) { 'monthly-bar' }

        before do
          stub(Bar::Line::EnterpriseSpend).new(*data) { bars }
          stub(bars).daily_bar.with_no_args { daily }
          stub(bars).monthly_bar.with_no_args { monthly }
        end

        it('has a sun') { expect(usage[0]).to eq(daily) }
        it('has a moon') { expect(usage[1]).to eq(monthly) }
      end

      context 'without a spend' do
        let(:data) { nil }

        it('has no sun and no moon') { expect(usage).to eq([]) }
      end
    end
  end
end
