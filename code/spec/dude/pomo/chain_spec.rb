require_relative '../../spec_helper'
require 'dude/pomo/chain'
require 'dude/pomo/phase'

describe Dude::Pomo::Chain do
  include RR::DSL

  let(:log) { [] }
  let(:gone) { nil }
  let(:state) { Object.new }
  let(:alert) { Object.new }
  let(:sleeper) { ->(secs) { log << [:sleep, secs] } }
  let(:work) { Dude::Pomo::Phase.first }
  let(:brk) { Dude::Pomo::Phase.new('break', 5, 1) }
  let(:pause) { nil }
  let(:nxt) { brk }
  let(:step) { Object.new }
  let(:last) { Object.new }
  let(:chain) do
    described_class.new(
      alert: alert, state: state, clock: -> { 1000 }, sleeper: sleeper
    )
  end

  before do
    stub(state).active? { log.last != gone }
    stub(state).write { |*line| log << line }
    stub(state).clear { log << :clear }
    stub(alert).ring { |phase| log << [:ring, phase.label] }
    stub(Dude::Pomo::Step).new { last }
    stub(Dude::Pomo::Step).new(work, 1000) { step }
    stub(step).phase { nxt }
    stub(step).pause { pause }
    stub(last).phase { nil }
    stub(last).pause { nil }
  end

  describe '#run' do
    before { chain.run(work) }

    context 'with a break after work' do
      let(:path) do
        [
          [:sleep, 1500],
          ['transitioning', 0, 1],
          [:ring, 'work'],
          ['break', 1300, 1],
          [:sleep, 300],
          ['transitioning', 0, 1],
          [:ring, 'break'],
          :clear
        ]
      end

      it 'goes on with the break and ends after it' do
        expect(log).to eq(path)
      end
    end

    context 'with a lunch pause after work' do
      let(:pause) { 1600 }
      let(:path) do
        [
          [:sleep, 1500],
          ['transitioning', 0, 1],
          [:ring, 'work'],
          ['paused', 1600, 1],
          [:sleep, 600],
          ['break', 1300, 1],
          [:sleep, 300],
          ['transitioning', 0, 1],
          [:ring, 'break'],
          :clear
        ]
      end

      it 'pauses until the lunch ends and goes on with the break' do
        expect(log).to eq(path)
      end
    end

    context 'in the evening with no next phase' do
      let(:nxt) { nil }
      let(:path) do
        [
          [:sleep, 1500],
          ['transitioning', 0, 1],
          [:ring, 'work'],
          :clear
        ]
      end

      it 'ends after the work alert' do
        expect(log).to eq(path)
      end
    end

    context 'when the status is gone in the sleep' do
      let(:gone) { [:sleep, 1500] }
      let(:path) { [[:sleep, 1500], :clear] }

      it 'stops without an alert' do
        expect(log).to eq(path)
      end
    end

    context 'when the status is gone after the alert' do
      let(:gone) { [:ring, 'work'] }
      let(:path) do
        [
          [:sleep, 1500],
          ['transitioning', 0, 1],
          [:ring, 'work'],
          :clear
        ]
      end

      it 'stops without a next phase' do
        expect(log).to eq(path)
      end
    end
  end

  describe '#write' do
    it 'writes the label, the end and the round of a phase' do
      chain.write(brk)
      expect(log).to eq([['break', 1300, 1]])
    end

    it 'counts from the time now by default' do
      stub(Time).now { Time.at(1000) }
      described_class.new(alert: alert, state: state).write(brk)
      expect(log).to eq([['break', 1300, 1]])
    end
  end
end
