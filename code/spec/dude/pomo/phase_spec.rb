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

  it 'gets nil for an unknown label' do
    expect(described_class.named('sideways')).to be_nil
  end
end
