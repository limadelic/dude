require_relative '../../spec_helper'
require 'dude/pomo/plan'
require 'dude/pomo/phase'

describe Dude::Pomo::Plan do
  let(:at) { ->(hour, min = 0) { Time.local(2026, 1, 5, hour, min).to_i } }
  let(:shown) do
    lambda do |moves|
      moves.map do |move|
        move.map { |x| x.is_a?(Dude::Pomo::Phase) ? [x.label, x.round] : x }
      end
    end
  end
  let(:turn) { ->(phase) { shown[described_class.new(phase).turn] } }
  let(:after) do
    ->(phase, now) { shown[described_class.new(phase).after(now)] }
  end
  let(:work) { Dude::Pomo::Phase.first }
  let(:brk) { Dude::Pomo::Phase.new('break', 5, 1) }
  let(:long) { Dude::Pomo::Phase.new('long break', 15, 1) }
  let(:work2) { Dude::Pomo::Phase.new('work', 25, 2) }
  let(:work4) { Dude::Pomo::Phase.new('work', 25, 4) }
  let(:pause_moves) { [[:pause, at[13], 1], [:rest, at[13]]] }
  let(:work_turn) do
    [
      [:wait, 1500], [:check], [:mark, 1],
      [:ring, work], [:check], [:follow, work]
    ]
  end
  let(:break_turn) do
    [
      [:wait, 300], [:check], [:mark, 1],
      [:ring, brk], [:check], [:follow, brk]
    ]
  end
  let(:long_turn) do
    [
      [:wait, 900], [:check], [:mark, 1],
      [:ring, long], [:check], [:follow, long]
    ]
  end

  it('gives the turn of work') { expect(turn[work]).to eq(shown[work_turn]) }

  it('gives the turn of break') { expect(turn[brk]).to eq(shown[break_turn]) }

  it('gives the turn of long break') do
    expect(turn[long]).to eq(shown[long_turn])
  end

  it('writes the break, then its turn, after work at 10:00') do
    expect(after[work, at[10]]).to eq(shown[[[:write, brk]]] + turn[brk])
  end

  it('pauses to 13:00 at lunch, then writes the break') do
    expect(after[work, at[12, 10]])
      .to eq(shown[pause_moves + [[:write, brk]]] + turn[brk])
  end

  it('writes the long break after round 4') do
    expect(after[work4, at[10]]).to eq(shown[[[:write, long]]] + turn[long])
  end

  it('writes the work of the next round after a break') do
    expect(after[brk, at[10]]).to eq(shown[[[:write, work2]]] + turn[work2])
  end

  it('only clears at 16:20') do
    expect(after[work, at[16, 20]]).to eq([[:clear]])
  end
end
