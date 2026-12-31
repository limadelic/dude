require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/minion/bash/timer'

module Dude
  describe Minion::Bash::Timer do
    let(:timer) { described_class.new('59', '999') }
    let(:ticks) { [0, 0, 60] }
    let(:alive) { true }
    let(:leader) { true }

    before do
      stub(Shell).set_group
      stub(Clock).now { ticks.shift }
      stub(Clock).pause
      stub(Shell).alive? { alive }
      stub(Shell).leader?(999) { leader }
      stub(Shell).signal_group
    end

    after { timer.call }

    it('goes in its own group first') { mock(Shell).set_group }

    it('looks at the pid every 0.05 seconds') { mock(Clock).pause(0.05) }

    context 'when the pid is gone' do
      let(:alive) { false }
      let(:leader) { false }

      it('ends without a signal') { dont_allow(Shell).signal_group }
    end

    context 'when the pid is not the leader of its group' do
      let(:leader) { false }

      it('ends without a signal') { dont_allow(Shell).signal_group }
    end

    it('sends TERM to the pid group') { mock(Shell).signal_group('TERM', 999) }

    it('waits 0.5 seconds after TERM') { mock(Clock).pause(0.5) }

    it('sends KILL to the pid group') { mock(Shell).signal_group('KILL', 999) }
  end
end
