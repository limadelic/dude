require_relative '../../spec_helper'
require 'dude/pomo/phase'
require 'dude/pomo/step'

describe Dude::Pomo::Step do
  let(:work) { Dude::Pomo::Phase.first }
  let(:brk) { Dude::Pomo::Phase.new('break', 5, 1) }
  let(:fourth) { Dude::Pomo::Phase.new('work', 25, 4) }
  let(:long) { Dude::Pomo::Phase.new('long break', 15, 1) }
  let(:at) { ->(hour, min = 0) { Time.local(2026, 1, 5, hour, min).to_i } }
  let(:lunch_end) { at.(13) }

  it 'goes from work at 10:00 to a break' do
    expect(described_class.new(work, at.(10)).phase.label).to eq('break')
  end

  it 'goes from a break to work of the next round' do
    next_phase = described_class.new(brk, at.(10)).phase
    expect([next_phase.label, next_phase.round]).to eq(['work', 2])
  end

  it 'goes from work of round 4 to a long break' do
    next_phase = described_class.new(fourth, at.(10)).phase
    expect([next_phase.label, next_phase.round]).to eq(['long break', 1])
  end

  it 'goes from a long break to work of round 1' do
    next_phase = described_class.new(long, at.(10)).phase
    expect([next_phase.label, next_phase.round]).to eq(['work', 1])
  end

  it 'has no pause at 11:59' do
    expect(described_class.new(work, at.(11, 59)).pause).to be_nil
  end

  it 'pauses to 13:00 at 12:00' do
    expect(described_class.new(work, at.(12)).pause).to eq(lunch_end)
  end

  it 'pauses to 13:00 at 12:59' do
    expect(described_class.new(work, at.(12, 59)).pause).to eq(lunch_end)
  end

  it 'has no pause at 13:00' do
    expect(described_class.new(work, at.(13)).pause).to be_nil
  end

  it 'goes on at 16:19' do
    expect(described_class.new(work, at.(16, 19)).phase).not_to be_nil
  end

  it 'has no next phase at 16:20' do
    expect(described_class.new(work, at.(16, 20)).phase).to be_nil
  end
end
