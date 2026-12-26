require_relative '../../spec_helper'
require 'dude/pomo/chain'
require 'dude/pomo/phase'

describe Dude::Pomo::Chain do
  include RR::DSL

  let(:state) { Object.new }
  let(:alert) { Object.new }
  let(:events) { [] }
  let(:slept) { [] }
  let(:work) { Dude::Pomo::Phase.first }
  let(:brk) { Dude::Pomo::Phase.new('break', 5, 1) }
  let(:last) { Object.new }
  let(:chain) do
    described_class.new(
      alert: alert, state: state, clock: -> { 1000 },
      sleeper: ->(secs) { slept << secs }
    )
  end

  before do
    stub(Dude::Pomo::Step).new { last }
    stub(last).phase { nil }
    stub(last).pause { nil }
    stub(state).active? { true }
    stub(state).write
    stub(state).clear
    stub(alert).ring
  end

  context 'with a break after work' do
    let(:step_work) { Object.new }

    before do
      stub(Dude::Pomo::Step).new(work, 1000) { step_work }
      stub(step_work).phase { brk }
      stub(step_work).pause { nil }
    end

    it 'goes on with the next phase, rings both and writes it' do
      mock(alert).ring(work)
      mock(alert).ring(brk)
      mock(state).write('break', 1300, 1)
      chain.run(work)
      expect(slept).to eq([1500, 300])
    end

    it 'clears without a next phase when the status is gone after the alert' do
      stub(alert).ring { stub(state).active? { false } }
      dont_allow(state).write('break', 1300, 1)
      mock(state).clear
      chain.run(work)
    end
  end

  context 'with a lunch pause after work' do
    let(:step_work) { Object.new }

    before do
      stub(Dude::Pomo::Step).new(work, 1000) { step_work }
      stub(step_work).phase { brk }
      stub(step_work).pause { 1600 }
    end

    it 'writes paused until the end and sleeps the rest' do
      mock(state).write('paused', 1600, 1)
      chain.run(work)
      expect(slept).to eq([1500, 600, 300])
    end
  end

  context 'in the evening with no next phase' do
    it 'rings the last phase and clears' do
      mock(alert).ring(work)
      mock(state).clear
      chain.run(work)
      expect(slept).to eq([1500])
    end
  end

  context 'when the status is gone in the sleep' do
    before { stub(state).active? { false } }

    it 'stops without an alert and clears' do
      dont_allow(alert).ring
      mock(state).clear
      chain.run(work)
    end
  end

  it 'writes transitioning before the alert rings' do
    stub(state).write('transitioning', 0, 1) { events << :transitioning }
    stub(alert).ring { events << :ring }
    chain.run(work)
    expect(events).to eq(%i[transitioning ring])
  end

  it 'writes the label, the end and the round of a phase' do
    mock(state).write('break', 1300, 1)
    chain.write(brk)
  end
end
