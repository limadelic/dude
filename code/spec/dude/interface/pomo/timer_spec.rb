require_relative '../../../spec_helper'
require 'dude/interface/pomo/timer'

module Dude
  module Interface
    module Pomo
      describe Timer do
        let(:calls) { [] }
        let(:phase) { Object.new }
        let(:ready) { Object.new }
        let(:state) { Object.new }
        let(:chain) { Object.new }
        let(:launcher) { Object.new }
        let(:running) { Object.new }
        let(:pid) { 42 }
        let(:shown) { 'pomo started: 25 min (work)' }
        let(:flagged) { 'pomo started: 25 min (work) -sound -msg' }
        let(:sut) do
          described_class.new(state: state, launcher: launcher, chain: chain)
        end

        before do
          stub(phase).minutes { 25 }
          stub(phase).label { 'work' }
          stub(Shell).pid { pid }
          stub(ready).call { calls << :ready }
          stub(Running).new(state: state) { running }
          stub(running).stop { calls << :running }
          stub(launcher).start do |&block|
            calls << :start
            block.call(ready)
          end
          stub(state).lock { |pid| calls << [:lock, pid] }
          stub(chain).write { |work| calls << [:write, work] }
          stub(chain).run { |work| calls << [:run, work] }
        end

        describe '#on' do
          let(:flags) { [] }
          let(:said) { shown }
          let(:run) { sut.on(phase, flags) }
          let(:steps) do
            [
              :running,
              :start,
              [:lock, pid],
              [:write, phase],
              :ready,
              [:run, phase]
            ]
          end

          before { mock(Terminal).puts(said) }

          it('runs the steps in order') do
            expect { run }.to change { calls }.to(steps)
          end

          it('says the phase it starts') { run }

          context 'with flags' do
            let(:flags) { ['-sound', '-msg'] }
            let(:said) { flagged }

            it('says the flags after the phase') { run }
          end
        end
      end
    end
  end
end
