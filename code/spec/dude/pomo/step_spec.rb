require_relative '../../spec_helper'
require 'dude/pomo/step'

describe Dude::Pomo::Step do
  include RR::DSL

  let(:phase) { Object.new }
  let(:at) { ->(hour, min = 0) { Time.local(2026, 1, 5, hour, min).to_i } }

  before { stub(phase).next { :next_phase } }

  {
    '10:00' => [[10, 0], :next_phase],
    '16:19' => [[16, 19], :next_phase],
    '16:20' => [[16, 20], nil]
  }.each do |label, (time, expected)|
    it "gives #{expected.inspect} at #{label}" do
      expect(described_class.new(phase, at.(*time)).phase).to eq(expected)
    end
  end

  let(:lunch_end) { at.(13) }

  {
    '11:59' => [[11, 59], false],
    '12:00' => [[12, 0], true],
    '12:59' => [[12, 59], true],
    '13:00' => [[13, 0], false]
  }.each do |label, (time, paused)|
    it "#{paused ? 'pauses' : 'has no pause'} at #{label}" do
      expect(described_class.new(phase, at.(*time)).pause)
        .to eq(paused ? lunch_end : nil)
    end
  end
end
