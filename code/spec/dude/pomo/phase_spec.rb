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

  it 'gives the seconds of a break' do
    expect(described_class.named('break').seconds).to eq(300)
  end

  it 'gives the seconds of a long break' do
    expect(described_class.named('long break').seconds).to eq(900)
  end

  {
    ['work', 25, 1] => ['break', 5, 1],
    ['break', 5, 1] => ['work', 25, 2],
    ['work', 25, 4] => ['long break', 15, 1],
    ['long break', 15, 1] => ['work', 25, 1]
  }.each do |from, to|
    it "goes from #{from[0]} to #{to[0]} of round #{to[2]}" do
      expect(described_class.new(*from).next)
        .to have_attributes(label: to[0], minutes: to[1], round: to[2])
    end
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

  it 'is equal to a phase of the same label, minutes and round' do
    expect(described_class.new('break', 5, 1))
      .to eq(described_class.new('break', 5, 1))
  end

  it 'is not equal to a phase of another round' do
    expect(described_class.new('work', 25, 1))
      .not_to eq(described_class.new('work', 25, 2))
  end

  it 'gets nil for an unknown label' do
    expect(described_class.named('sideways')).to be_nil
  end

  it 'is no break for work' do
    expect(described_class.named('work')).not_to be_break
  end

  it 'is a break for break' do
    expect(described_class.named('break')).to be_break
  end

  it 'is a break for long break' do
    expect(described_class.named('long break')).to be_break
  end
end
