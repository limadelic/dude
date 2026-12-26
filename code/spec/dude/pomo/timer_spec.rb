require_relative '../../spec_helper'
require 'dude/pomo/timer'
require 'stringio'

describe Dude::Pomo::Timer do
  include RR::DSL

  let(:calls) { [] }
  let(:out) { StringIO.new }
  let(:phase) { Dude::Pomo::Phase.first }
  let(:ready) { -> { calls << :ready } }
  let(:state) { Object.new }
  let(:chain) { Object.new }
  let(:launcher) { Object.new }
  let(:old) { Object.new }
  let(:sut) do
    described_class.new(
      state: state, launcher: launcher, chain: chain, out: out
    )
  end

  before do
    stub(Dude::Pomo::Old).new(state: state) { old }
    stub(old).stop { calls << :old }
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

    before { sut.on(phase, flags) }

    it 'stops the old timer, starts, then locks, writes, says ready and runs' do
      expect(calls).to eq(
        [
          :old,
          :start,
          [:lock, Process.pid],
          [:write, phase],
          :ready,
          [:run, phase]
        ]
      )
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
