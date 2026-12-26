require_relative '../../spec_helper'
require 'dude/pomo/phase'

describe Dude::Pomo::Phase do
  it 'starts with work of round 1' do
    expect(described_class.first)
      .to have_attributes(label: 'work', minutes: 25, round: 1)
  end

  it 'gives the seconds of its minutes' do
    expect(described_class.first.seconds).to eq(1500)
  end

  it 'goes from work to a break of the same round' do
    expect(described_class.first.next)
      .to have_attributes(label: 'break', minutes: 5, round: 1)
  end

  it 'goes from a break to work of the next round' do
    phase = described_class.new('break', 5, 1)
    expect(phase.next).to have_attributes(label: 'work', minutes: 25, round: 2)
  end

  it 'goes from work of round 4 to a long break' do
    phase = described_class.new('work', 25, 4)
    expect(phase.next)
      .to have_attributes(label: 'long break', minutes: 15, round: 1)
  end

  it 'goes from the long break to work of round 1' do
    phase = described_class.new('long break', 15, 1)
    expect(phase.next).to have_attributes(label: 'work', minutes: 25, round: 1)
  end

  [
    ['work', 25, 1],
    ['break', 5, 1],
    ['long break', 15, 1]
  ].each do |label, minutes, round|
    it "gets the #{label} phase by its label" do
      expect(described_class.named(label))
        .to have_attributes(label: label, minutes: minutes, round: round)
    end
  end

  it 'gets nil for an unknown label' do
    expect(described_class.named('sideways')).to be_nil
  end
end
