require_relative '../../../spec_helper'
require 'dude/interface/pomo/step'

module Dude
  module Interface
    module Pomo
      describe Step do
        let(:phase) { Object.new }
        let(:next_phase) { Object.new }
        let(:lunch_end) { at(13) }

        before { stub(phase).next { next_phase } }

        def at(hour, min = 0) = Time.local(2026, 1, 5, hour, min).to_i

        def step(hour, min = 0) = described_class.new(phase, at(hour, min))

        { '10:00' => [10, 0], '16:19' => [16, 19] }.each do |label, time|
          it("next phase at #{label}") do
            expect(step(*time).phase).to eq(next_phase)
          end
        end

        it('no phase at 16:20') { expect(step(16, 20).phase).to be_nil }

        { '12:00' => [12, 0], '12:59' => [12, 59] }.each do |label, time|
          it("pauses #{label}") { expect(step(*time).pause).to eq(lunch_end) }
        end

        { '11:59' => [11, 59], '13:00' => [13, 0] }.each do |label, time|
          it("no pause at #{label}") { expect(step(*time).pause).to be_nil }
        end
      end
    end
  end
end
