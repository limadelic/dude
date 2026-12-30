require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/period'

module Dude
  module Dudes
    describe Talk::Loops::Period do
      {
        '4-59/10 * * * *' => 'Every 10 minutes',
        '9-59/10 * * * *' => 'Every 10 minutes',
        '0-30/10 * * * *' =>
          'Every 10 minutes, minutes 00 through 30 past the hour',
        '4-30/10 * * * *' =>
          'Every 10 minutes, minutes 04 through 30 past the hour',
        '30-59/10 * * * *' =>
          'Every 10 minutes, minutes 30 through 59 past the hour',
        '10-59/10 * * * *' =>
          'Every 10 minutes, minutes 10 through 59 past the hour',
        '4-59/10 9-17 * * *' => 'Every 10 minutes, between 9:00 AM and 5:59 PM',
        '4-59/10 * 1 * *' => 'Every 10 minutes, on day 1 of the month',
        '*/10 9-17 * * *' => 'Every 10 minutes, between 9:00 AM and 5:59 PM',
        '5 * * * *' => 'At 05 minutes past the hour',
        '4-59 * * * *' => 'Minutes 04 through 59 past the hour',
        '0 9 * * *' => 'At 9:00 AM',
        '0 9 * * 1' => 'At 9:00 AM, only on Monday'
      }.each do |cron, words|
        it "says #{words} for #{cron}" do
          expect(described_class.new(cron).to_s).to eq(words)
        end
      end
    end
  end
end
