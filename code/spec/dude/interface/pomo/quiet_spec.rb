require_relative '../../../spec_helper'
require 'dude/interface/pomo/quiet'

module Dude
  module Interface
    module Pomo
      describe Quiet do
        def at(hour, min = 0, sec = 0)
          described_class.new(Time.local(2026, 12, 25, hour, min, sec).to_i)
        end

        {
          '11:59:59' => [[11, 59, 59], false],
          '12:00:00' => [[12, 0, 0], true],
          '12:59:59' => [[12, 59, 59], true],
          '13:00:00' => [[13, 0, 0], false]
        }.each do |label, (time, lunch)|
          it "#{lunch ? 'is' : 'is not'} lunch at #{label}" do
            expect(at(*time).lunch?).to be(lunch)
          end
        end

        {
          '13:00:00' => [[13, 0, 0], false],
          '16:19:59' => [[16, 19, 59], false],
          '16:20:00' => [[16, 20, 0], true],
          '17:05:00' => [[17, 5, 0], true],
          '23:59:00' => [[23, 59, 0], true]
        }.each do |label, (time, evening)|
          it "#{evening ? 'is' : 'is not'} evening at #{label}" do
            expect(at(*time).evening?).to be(evening)
          end
        end

        it 'ends lunch at 13:00 of the same day' do
          expect(at(12, 10).lunch_end).to eq(Time.local(2026, 12, 25, 13).to_i)
        end
      end
    end
  end
end
