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
end
