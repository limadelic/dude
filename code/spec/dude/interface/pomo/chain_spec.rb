require_relative '../../../spec_helper'
require 'dude/interface/pomo/chain'
require 'dude/interface/pomo/step'

module Dude
  module Interface
    module Pomo
      describe Chain do
        let(:work) { Object.new }
        let(:brk) { Object.new }
        let(:state) { Object.new }
        let(:alert) { Object.new }
        let(:step) { Object.new }
        let(:next_step) { Object.new }
        let(:chain) { described_class.new(alert: alert, state: state) }

        before do
          stub(work).label { 'work' }
          stub(work).seconds { 1500 }
          stub(work).round { 1 }
          stub(brk).label { 'break' }
          stub(brk).seconds { 300 }
          stub(brk).round { 1 }
          stub(Clock).now { Time.at(1000) }
        end

        describe '#run' do
          context 'with the phase ended' do
            before do
              mock(Clock).pause(1500)
              stub(state).active? { false }
              stub(state).clear
            end

            it('sleeps the seconds of the phase') { chain.run(work) }
          end

          context 'with no status after the sleep' do
            before do
              mock(Clock).pause(1500).ordered
              mock(state).active? { false }.ordered
              mock(state).clear.ordered
              dont_allow(alert).ring(anything)
            end

            it('clears and does not ring') { chain.run(work) }
          end

          context 'with a status at the end of the phase' do
            before do
              stub(Clock).pause(1500)
              mock(state).active? { true }
              mock(state).active? { false }
              mock(state).write('transitioning', 0, 1).ordered
              mock(alert).ring(work).ordered
              stub(state).clear
            end

            it('marks the phase transitioning, then rings') { chain.run(work) }
          end

          context 'with the evening and no next phase' do
            before do
              mock(Clock).pause(1500)
              mock(state).active? { true }
              mock(state).active? { true }
              mock(state).write('transitioning', 0, 1)
              mock(alert).ring(work)
              mock(Step).new(work, 1000) { step }
              stub(step).phase { nil }
              mock(state).clear
            end

            it('clears at the evening with no next phase') { chain.run(work) }
          end

          context 'with the status gone after the ring' do
            before do
              mock(Clock).pause(1500)
              mock(state).active? { true }
              mock(state).write('transitioning', 0, 1)
              mock(alert).ring(work)
              mock(state).active? { false }
              mock(state).clear
              dont_allow(Step).new(anything, anything)
            end

            it('clears and writes no next phase') { chain.run(work) }
          end

          context 'with a next phase' do
            before do
              mock(Clock).pause(1500)
              mock(Clock).pause(300)
              stub(state).active? { true }
              mock(state).write('transitioning', 0, 1).twice
              mock(alert).ring(work)
              mock(alert).ring(brk)
              mock(Step).new(work, 1000) { next_step }
              mock(Step).new(brk, 1000) { step }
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
              mock(Clock).pause(1500).ordered
              mock(state).active? { true }
              mock(state).write('transitioning', 0, 1).ordered
              mock(alert).ring(work).ordered
              mock(state).active? { true }
              mock(Step).new(work, 1000) { next_step }
              stub(next_step).phase { brk }
              stub(next_step).pause { 1600 }
              mock(state).write('paused', 1600, 1).ordered
              mock(Clock).pause(600).ordered
              mock(state).write('break', 1300, 1).ordered
              mock(Clock).pause(300).ordered
              mock(state).active? { false }
              mock(state).clear
            end

            it('pauses at lunch and sleeps to its end by the clock') do
              chain.run(work)
            end
          end
        end

        describe '#write' do
          context 'with the clock at 1000' do
            before { mock(state).write('break', 1300, 1) }

            it('writes the label, the end and the round') { chain.write(brk) }
          end
        end
      end
    end
  end
end
