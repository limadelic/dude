require_relative '../../spec_helper'
require 'dude/pomo/timer'
require 'stringio'

describe Dude::Pomo::Timer do
  include RR::DSL

  let(:calls) { [] }
  let(:out) { StringIO.new }
  let(:phase) { Object.new }
  let(:ready) { Object.new }
  let(:state) { Object.new }
  let(:chain) { Object.new }
  let(:launcher) { Object.new }
  let(:running) { Object.new }
  let(:sut) do
    described_class.new(
      state: state, launcher: launcher, chain: chain, out: out
    )
  end

  before do
    stub(phase).minutes { 25 }
    stub(phase).label { 'work' }
    stub(ready).call { calls << :ready }
    stub(Dude::Pomo::Running).new(state: state) { running }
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
    let(:steps) do
      [
        :running,
        :start,
        [:lock, Process.pid],
        [:write, phase],
        :ready,
        [:run, phase]
      ]
    end

    before { sut.on(phase, flags) }

    it 'stops the running timer, starts, locks, writes, says ready, runs' do
      expect(calls).to eq(steps)
    end

    it 'says the phase it starts' do
      expect(out.string).to eq("pomo started: 25 min (work)\n")
    end

    context 'with flags' do
      let(:flags) { ['-sound', '-msg'] }

      it 'says the flags after the phase it starts' do
        expect(out.string).to eq("pomo started: 25 min (work) -sound -msg\n")
      end
    end
  end
end
