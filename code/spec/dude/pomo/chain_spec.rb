require_relative '../../spec_helper'
require 'dude/pomo/chain'
require 'dude/pomo/phase'
require 'dude/pomo/step'

describe Dude::Pomo::Chain do
  include RR::DSL

  let(:work) { Dude::Pomo::Phase.first }
  let(:brk) { Dude::Pomo::Phase.new('break', 5, 1) }
  let(:state) { Object.new }
  let(:alert) { Object.new }
  let(:sleeper) { ->(_secs) {} }
  let(:step) { Object.new }
  let(:next_step) { Object.new }
  let(:chain) do
    described_class.new(
      alert: alert, state: state, clock: -> { 1000 }, sleeper: sleeper
    )
  end

  describe '#run' do
    context 'with the phase ended' do
      before do
        mock(sleeper).call(1500)
        stub(state).active? { false }
        stub(state).clear
      end

      it('sleeps the seconds of the phase') { chain.run(work) }
    end

    context 'with no status after the sleep' do
      before do
        mock(sleeper).call(1500).ordered
        mock(state).active? { false }.ordered
        mock(state).clear.ordered
        dont_allow(alert).ring(anything)
      end

      it('clears and does not ring') { chain.run(work) }
    end

    context 'with a status at the end of the phase' do
      before do
        mock(sleeper).call(1500)
        mock(state).active? { true }
        mock(state).active? { true }
        mock(state).write('transitioning', 0, 1).ordered
        mock(alert).ring(work).ordered
        mock(Dude::Pomo::Step).new(work, 1000) { step }
        stub(step).phase { nil }
        mock(state).clear
      end

      it('marks the phase transitioning, then rings') { chain.run(work) }
    end

    context 'with the evening and no next phase' do
      before do
        mock(sleeper).call(1500)
        mock(state).active? { true }
        mock(state).active? { true }
        mock(state).write('transitioning', 0, 1)
        mock(alert).ring(work)
        mock(Dude::Pomo::Step).new(work, 1000) { step }
        stub(step).phase { nil }
        mock(state).clear
      end

      it('clears at the evening with no next phase') { chain.run(work) }
    end

    context 'with the status gone after the ring' do
      before do
        mock(sleeper).call(1500)
        mock(state).active? { true }
        mock(state).write('transitioning', 0, 1)
        mock(alert).ring(work)
        mock(state).active? { false }
        mock(state).clear
        dont_allow(Dude::Pomo::Step).new(anything, anything)
      end

      it('clears and writes no next phase') { chain.run(work) }
    end

    context 'with a next phase' do
      before do
        mock(sleeper).call(1500)
        mock(sleeper).call(300)
        stub(state).active? { true }
        mock(state).write('transitioning', 0, 1).twice
        mock(alert).ring(work)
        mock(alert).ring(brk)
        mock(Dude::Pomo::Step).new(work, 1000) { next_step }
        mock(Dude::Pomo::Step).new(brk, 1000) { step }
        stub(next_step).phase { brk }
        stub(next_step).pause { nil }
        stub(step).phase { nil }
        mock(state).write('break', 1300, 1)
        mock(state).clear
      end

      it('writes the next phase and goes on with it') { chain.run(work) }
    end

    context 'with a lunch pause' do
      before do
        mock(sleeper).call(1500).ordered
        mock(state).active? { true }
        mock(state).write('transitioning', 0, 1).ordered
        mock(alert).ring(work).ordered
        mock(state).active? { true }
        mock(Dude::Pomo::Step).new(work, 1000) { next_step }
        stub(next_step).phase { brk }
        stub(next_step).pause { 1600 }
        mock(state).write('paused', 1600, 1).ordered
        mock(sleeper).call(600).ordered
        mock(state).write('break', 1300, 1).ordered
        mock(sleeper).call(300).ordered
        mock(state).active? { false }
        mock(state).clear
      end

      it('pauses at lunch and sleeps to its end by the clock') do
        chain.run(work)
      end
    end
  end

  describe '#write' do
    context 'with the clock given' do
      before { mock(state).write('break', 1300, 1) }

      it('writes the label, the end and the round') { chain.write(brk) }
    end

    context 'with no clock given' do
      let(:no_clock) { described_class.new(alert: alert, state: state) }

      before do
        stub(Time).now { Time.at(1000) }
        mock(state).write('break', 1300, 1)
      end

      it('counts from the time now') { no_clock.write(brk) }
    end
  end
end
