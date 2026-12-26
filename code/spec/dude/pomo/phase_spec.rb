require_relative '../../spec_helper'
require 'dude/pomo/phase'

describe Dude::Pomo::Phase do
  def step(phase)
    [phase.label, phase.minutes, phase.round]
  end

  it 'starts with work of round 1' do
    expect(step(described_class.first)).to eq(['work', 25, 1])
  end

  it 'gives the seconds of its minutes' do
    expect(described_class.first.seconds).to eq(1500)
  end

  it 'goes from work to a break of the same round' do
    expect(step(described_class.first.next)).to eq(['break', 5, 1])
  end

  it 'goes from a break to work of the next round' do
    phase = described_class.new('break', 5, 1)
    expect(step(phase.next)).to eq(['work', 25, 2])
  end

  it 'goes from work of round 4 to a long break' do
    phase = described_class.new('work', 25, 4)
    expect(step(phase.next)).to eq(['long break', 15, 1])
  end

  it 'goes from the long break to work of round 1' do
    phase = described_class.new('long break', 15, 1)
    expect(step(phase.next)).to eq(['work', 25, 1])
  end

  it 'gets the work phase by its label' do
    expect(step(described_class.named('work'))).to eq(['work', 25, 1])
  end

  it 'gets the break phase by its label' do
    expect(step(described_class.named('break'))).to eq(['break', 5, 1])
  end

  it 'gets the long break phase by its label' do
    expect(step(described_class.named('long break')))
      .to eq(['long break', 15, 1])
  end

  it 'gets nil for an unknown label' do
    expect(described_class.named('sideways')).to be_nil
  end

  it 'runs one full cycle of nine phases and starts over' do
    phases = Array.new(8).each_with_object([described_class.first]) do |_, all|
      all << all.last.next
    end
    expect(phases.map { |phase| step(phase) })
      .to eq(
        [
          ['work', 25, 1], ['break', 5, 1], ['work', 25, 2],
          ['break', 5, 2], ['work', 25, 3], ['break', 5, 3],
          ['work', 25, 4], ['long break', 15, 1], ['work', 25, 1]
        ]
      )
  end
end
