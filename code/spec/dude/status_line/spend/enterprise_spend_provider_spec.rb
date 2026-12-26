require_relative '../../../spec_helper'
require_relative '../../../examples/shared'
require 'dude/status_line/spend/enterprise_spend_provider'
require 'dude/status_line/spend/daily_checkpoint'

describe Dude::StatusLine::Spend::EnterpriseSpendProvider do
  include_context 'made-up home'

  describe '#calculate_today_spend' do
    it 'is the month spend minus the spend at the day start' do
      Dude::StatusLine::Spend::DailyCheckpoint.new.write(
        spent: 40.0, date: '2026-06-15'
      )
      sut = described_class.new({})

      expect(sut.send(:calculate_today_spend, 50.0)).to eq(10.0)
    end
  end
end
