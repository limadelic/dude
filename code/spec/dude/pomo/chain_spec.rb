require_relative '../../spec_helper'
require 'dude/pomo/chain'
require 'dude/pomo/phase'
require 'dude/pomo/plan'

describe Dude::Pomo::Chain do
  include RR::DSL

  let(:work) { Dude::Pomo::Phase.first }
  let(:brk) { Dude::Pomo::Phase.new('break', 5, 1) }
  let(:state) { Object.new }
  let(:alert) { Object.new }
  let(:sleeper) { ->(_secs) {} }
  let(:chain) do
    described_class.new(
      alert: alert, state: state, clock: -> { 1000 }, sleeper: sleeper
    )
  end

  describe '#play' do
    context 'with a wait' do
      before { mock(sleeper).call(300) }

      it('sleeps the seconds') { chain.play([[:wait, 300]]) }
    end

    context 'with a check of an active status' do
      before do
        mock(state).active? { true }
        mock(sleeper).call(300)
      end

      it('goes on with the next move') { chain.play([[:check], [:wait, 300]]) }
    end

    context 'with a check of no status' do
      before do
        mock(state).active? { false }
        mock(state).clear
        dont_allow(sleeper).call(300)
      end

      it('clears and stops') { chain.play([[:check], [:wait, 300]]) }
    end

    context 'with a mark' do
      before { mock(state).write('transitioning', 0, 1) }

      it('marks the phase as transitioning') { chain.play([[:mark, 1]]) }
    end

    context 'with a ring' do
      before { mock(alert).ring(work) }

      it('rings the alert') { chain.play([[:ring, work]]) }
    end

    context 'with a write' do
      before { mock(state).write('break', 1300, 1) }

      it('writes the phase and its end') { chain.play([[:write, brk]]) }
    end

    context 'with a pause' do
      before { mock(state).write('paused', 1600, 1) }

      it('writes the pause until its end') { chain.play([[:pause, 1600, 1]]) }
    end

    context 'with a rest' do
      before { mock(sleeper).call(600) }

      it('sleeps until the end by the clock') { chain.play([[:rest, 1600]]) }
    end

    context 'with a follow' do
      let(:plan) { Object.new }

      before do
        mock(Dude::Pomo::Plan).new(work) { plan }
        mock(plan).after(1000) { [[:wait, 300]] }
        mock(sleeper).call(300)
      end

      it('plays what the plan says after now') { chain.play([[:follow, work]]) }
    end

    context 'with a clear' do
      before { mock(state).clear }

      it('clears the state') { chain.play([[:clear]]) }
    end

    context 'with a turn' do
      let(:plan) { Object.new }

      before do
        mock(Dude::Pomo::Plan).new(work) { plan }
        mock(plan).turn { [[:wait, 300]] }
        mock(sleeper).call(300)
      end

      it('plays the turn of the phase') { chain.play([[:turn, work]]) }

      it('runs the turn of the phase') { chain.run(work) }
    end
  end

  describe '#write' do
    context 'with the clock given' do
      before { mock(state).write('break', 1300, 1) }

      it('writes the label, the end and the round') { chain.write(brk) }
    end

    context 'with no clock given' do
      before do
        stub(Time).now { Time.at(1000) }
        mock(state).write('break', 1300, 1)
      end

      let(:no_clock) { described_class.new(alert: alert, state: state) }

      it('counts from the time now') { no_clock.write(brk) }
    end
  end
end
