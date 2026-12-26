require_relative '../../spec_helper'
require 'dude/pomo/timer'

describe Dude::Pomo::Timer do
  include RR::DSL

  let(:calls) { [] }
  let(:phase) { Object.new }
  let(:state) { Object.new }
  let(:alert) { Object.new }
  let(:old) { Object.new }
  let(:sut) { described_class.new(state: state, alert: alert) }

  before do
    stub(phase).minutes { 25 }
    stub(phase).label { 'work' }
    stub(Dude::Pomo::Old).new(state: state) { old }
    stub(old).stop { calls << :stop }
    stub(sut).start { calls << :start }
    stub(sut).puts { nil }
  end

  it 'stops the old timer and then starts the new one' do
    sut.on(phase)
    expect(calls).to eq(%i[stop start])
  end

  context 'with a break phase' do
    before do
      stub(phase).minutes { 5 }
      stub(phase).label { 'break' }
    end

    it 'says the break phase it starts' do
      mock(sut).puts('pomo started: 5 min (break)')
      sut.on(phase)
    end
  end

  describe '#chain' do
    let(:work) { Object.new }
    let(:brk) { Object.new }
    let(:quiet) { Object.new }
    let(:active) { [true, false] }
    let(:timer) do
      described_class.new(
        state: state, clock: -> { 1000 },
        sleeper: ->(_secs) { nil }, alert: alert
      )
    end

    before do
      stub(work).seconds { 1500 }
      stub(work).round { 1 }
      stub(work).next { brk }
      stub(brk).label { 'break' }
      stub(brk).seconds { 300 }
      stub(brk).round { 1 }
      stub(Dude::Pomo::Quiet).new { quiet }
      stub(quiet).evening? { false }
      stub(quiet).lunch? { false }
      stub(state).active? { active.shift }
      stub(state).write
      stub(state).clear
      stub(alert).ring
    end

    context 'when the status is gone at the end of a phase' do
      let(:active) { [false] }

      it 'does not ring' do
        dont_allow(alert).ring
        timer.chain(work)
      end
    end

    it 'ends the chain when the status is gone after the alert' do
      mock(alert).ring(work)
      dont_allow(work).next
      timer.chain(work)
    end

    context 'through work and the break' do
      let(:active) { [true, true, true, false] }

      it 'rings work and then the break, one alert each' do
        mock(alert).ring(work)
        mock(alert).ring(brk)
        timer.chain(work)
      end
    end

    context 'at 16:20' do
      let(:active) { [true, true] }
      before { stub(quiet).evening? { true } }

      it 'rings the last phase one time and ends' do
        mock(alert).ring(work)
        dont_allow(work).next
        timer.chain(work)
      end
    end
  end
end
