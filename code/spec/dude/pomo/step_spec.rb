require_relative '../../spec_helper'
require 'dude/pomo/step'

describe Dude::Pomo::Step do
  include RR::DSL

  let(:phase) { Object.new }
  let(:next_phase) { Object.new }
  let(:lunch_end) { at(13) }

  before { stub(phase).next { next_phase } }

  def at(hour, min = 0)
    Time.local(2026, 1, 5, hour, min).to_i
  end

  def step(hour, min = 0)
    described_class.new(phase, at(hour, min))
  end

  {
    '10:00' => [[10, 0], true],
    '16:19' => [[16, 19], true],
    '16:20' => [[16, 20], false]
  }.each do |label, (time, next_due)|
    it "#{next_due ? 'gives the next phase' : 'gives no phase'} at #{label}" do
      expect(step(*time).phase).to eq(next_due ? next_phase : nil)
    end
  end

  {
    '11:59' => [[11, 59], false],
    '12:00' => [[12, 0], true],
    '12:59' => [[12, 59], true],
    '13:00' => [[13, 0], false]
  }.each do |label, (time, paused)|
    it "#{paused ? 'pauses' : 'has no pause'} at #{label}" do
      expect(step(*time).pause).to eq(paused ? lunch_end : nil)
    end
  end
end
