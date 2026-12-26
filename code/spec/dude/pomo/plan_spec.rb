require_relative '../../spec_helper'
require 'dude/pomo/plan'
require 'dude/pomo/phase'

describe Dude::Pomo::Plan do
  at = ->(hour, min = 0) { Time.local(2026, 1, 5, hour, min).to_i }
  work = Dude::Pomo::Phase.first
  brk = Dude::Pomo::Phase.new('break', 5, 1)
  long = Dude::Pomo::Phase.new('long break', 15, 1)
  work2 = Dude::Pomo::Phase.new('work', 25, 2)
  work4 = Dude::Pomo::Phase.new('work', 25, 4)

  [
    [
      'writes the break after work at 10:00', work, at.(10),
      [[:write, brk], [:turn, brk]]
    ],
    [
      'pauses at lunch, then writes the break', work, at.(12, 10),
      [
        [:pause, at.(13), 1], [:rest, at.(13)],
        [:write, brk], [:turn, brk]
      ]
    ],
    [
      'writes the long break after round 4', work4, at.(10),
      [[:write, long], [:turn, long]]
    ],
    [
      'writes the work of round 2 after a break', brk, at.(10),
      [[:write, work2], [:turn, work2]]
    ],
    [
      'writes the work of round 1 after a long break', long, at.(10),
      [[:write, work], [:turn, work]]
    ],
    ['only clears at 16:20', work, at.(16, 20), [[:clear]]]
  ].each do |name, phase, time, moves|
    it(name) do
      expect(described_class.new(phase).after(time)).to eq(moves)
    end
  end

  it 'gives the turn of a break' do
    expect(described_class.new(brk).turn).to eq(
      [
        [:wait, 300], [:check], [:mark, 1],
        [:ring, brk], [:check], [:follow, brk]
      ]
    )
  end

  [[work, 1500], [brk, 300], [long, 900]].each do |phase, secs|
    it("waits #{secs} seconds first for #{phase.label}") do
      expect(described_class.new(phase).turn.first).to eq([:wait, secs])
    end
  end
end
