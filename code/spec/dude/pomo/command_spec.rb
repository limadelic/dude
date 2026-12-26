require_relative '../../spec_helper'
require 'dude/pomo/command'

describe Dude::Pomo::Command do
  include RR::DSL

  let(:timer) { Object.new }
  let(:alert) { Object.new }
  let(:sut) { described_class.new }

  before { stub(Dude::Pomo::Timer).new(alert: alert) { timer } }

  it 'rings sound and dialog with no minus word' do
    mock(Dude::Pomo::Alert).new(sound: true, msg: true) { alert }
    mock(timer).on(anything, []) { |phase| expect(phase.label).to eq('work') }
    sut.run([])
  end

  it 'turns the sound off for -sound' do
    mock(Dude::Pomo::Alert).new(sound: false, msg: true) { alert }
    mock(timer).on(anything, %w[-sound])
    sut.run(%w[-sound])
  end

  it 'turns the dialog off for -msg' do
    mock(Dude::Pomo::Alert).new(sound: true, msg: false) { alert }
    mock(timer).on(anything, %w[-msg])
    sut.run(%w[-msg])
  end

  it 'turns both off for -sound -msg' do
    mock(Dude::Pomo::Alert).new(sound: false, msg: false) { alert }
    mock(timer).on(anything, %w[-sound -msg])
    sut.run(%w[-sound -msg])
  end

  it 'takes the phase after a minus word' do
    mock(Dude::Pomo::Alert).new(sound: false, msg: true) { alert }
    mock(timer).on(anything, %w[-sound]) do |phase|
      expect(phase.label).to eq('break')
    end
    sut.run(%w[-sound break])
  end

  it 'aborts on an unknown minus word and starts nothing' do
    dont_allow(timer).on(anything, anything)
    expect { sut.run(%w[-gecko]) }.to raise_error(SystemExit)
  end
end
