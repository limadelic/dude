require_relative '../../spec_helper'
require 'dude/pomo/chain'

describe Dude::Pomo::Chain do
  include RR::DSL

  let(:state) { Object.new }
  let(:alert) { Object.new }
  let(:events) { [] }
  let(:slept) { [] }
  let(:work) { Object.new }
  let(:brk) { Object.new }
  let(:step_work) { Object.new }
  let(:step_brk) { Object.new }
  let(:chain) do
    described_class.new(
      alert: alert, state: state, clock: -> { 1000 },
      sleeper: ->(secs) { slept << secs }
    )
  end

  before do
    stub(work).seconds { 1500 }
    stub(work).round { 1 }
    stub(work).label { 'work' }
    stub(brk).seconds { 300 }
    stub(brk).round { 1 }
    stub(brk).label { 'break' }
    stub(Dude::Pomo::Step).new(work, 1000) { step_work }
    stub(Dude::Pomo::Step).new(brk, 1000) { step_brk }
    stub(step_work).phase { nil }
    stub(step_work).pause { nil }
    stub(step_brk).phase { nil }
    stub(step_brk).pause { nil }
    stub(state).active? { true }
    stub(state).write
    stub(state).clear
    stub(alert).ring
  end

  it 'goes on with the next phase, rings both and writes it' do
    stub(step_work).phase { brk }
    mock(alert).ring(work)
    mock(alert).ring(brk)
    mock(state).write('break', 1300, 1)
    chain.run(work)
    expect(slept).to eq([1500, 300])
  end

  it 'pauses over lunch, writes paused until the end and sleeps the rest' do
    stub(step_work).phase { brk }
    stub(step_work).pause { 1600 }
    mock(state).write('paused', 1600, 1)
    chain.run(work)
    expect(slept).to eq([1500, 600, 300])
  end

  it 'ends in the evening, rings the last phase and clears' do
    mock(alert).ring(work)
    mock(state).clear
    chain.run(work)
    expect(slept).to eq([1500])
  end

  it 'stops without an alert when the status is gone in the sleep' do
    stub(state).active? { false }
    dont_allow(alert).ring
    mock(state).clear
    chain.run(work)
  end

  it 'clears without a next phase when the status is gone after the alert' do
    stub(step_work).phase { brk }
    stub(alert).ring { stub(state).active? { false } }
    dont_allow(state).write('break', 1300, 1)
    mock(state).clear
    chain.run(work)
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
