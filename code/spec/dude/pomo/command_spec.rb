require_relative '../../spec_helper'
require 'dude/pomo/command'

describe Dude::Pomo::Command do
  include RR::DSL

  let(:timer) { Object.new }
  let(:alert) { Object.new }
  let(:work) { Object.new }
  let(:brk) { Object.new }
  let(:sut) { described_class.new }

  before do
    stub(Dude::Pomo::Timer).new(alert: alert) { timer }
    stub(sut).abort { raise SystemExit }
    stub(work).label { 'work' }
    stub(brk).label { 'break' }
    stub(Dude::Pomo::Phase).named('work') { work }
    stub(Dude::Pomo::Phase).named('break') { brk }
  end

  it 'rings sound and dialog with no minus word' do
    mock(Dude::Pomo::Alert).new(sound: true, msg: true) { alert }
    mock(timer).on(work, [])
    sut.run([])
  end

  it 'turns the sound off for -sound' do
    mock(Dude::Pomo::Alert).new(sound: false, msg: true) { alert }
    mock(timer).on(work, %w[-sound])
    sut.run(%w[-sound])
  end

  it 'turns the dialog off for -msg' do
    mock(Dude::Pomo::Alert).new(sound: true, msg: false) { alert }
    mock(timer).on(work, %w[-msg])
    sut.run(%w[-msg])
  end

  it 'turns both off for -sound -msg' do
    mock(Dude::Pomo::Alert).new(sound: false, msg: false) { alert }
    mock(timer).on(work, %w[-sound -msg])
    sut.run(%w[-sound -msg])
  end

  it 'takes the phase after a minus word' do
    mock(Dude::Pomo::Alert).new(sound: false, msg: true) { alert }
    mock(timer).on(brk, %w[-sound])
    sut.run(%w[-sound break])
  end

  it 'aborts on an unknown minus word and starts nothing' do
    dont_allow(timer).on(anything, anything)
    expect { sut.run(%w[-gecko]) }.to raise_error(SystemExit)
  end

  context 'with an unknown phase' do
    before do
      stub(Dude::Pomo::Alert).new { alert }
      stub(Dude::Pomo::Phase).named('gecko') { nil }
    end

    it 'aborts and starts nothing' do
      dont_allow(timer).on(anything, anything)
      expect { sut.run(%w[gecko]) }.to raise_error(SystemExit)
    end
  end
end
