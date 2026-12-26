require_relative '../../spec_helper'
require 'dude/pomo/command'

describe Dude::Pomo::Command do
  include RR::DSL

  let(:timer) { Object.new }
  let(:alert) { Object.new }
  let(:phase) { Object.new }
  let(:order) { Object.new }
  let(:sut) { described_class.new }
  let(:label) { 'work' }
  let(:flags) { [] }
  let(:sound) { true }
  let(:msg) { true }
  let(:unknown) { nil }

  before do
    stub(Dude::Pomo::Order).new(anything) { order }
    stub(order).label { label }
    stub(order).flags { flags }
    stub(order).sound? { sound }
    stub(order).msg? { msg }
    stub(order).unknown { unknown }
    stub(order).error { 'ERROR: text' }
    stub(Dude::Pomo::Phase).named(label) { phase }
    stub(Dude::Pomo::Alert).new(sound: sound, msg: msg) { alert }
    stub(Dude::Pomo::Timer).new(alert: alert) { timer }
    stub(timer).on { nil }
  end

  it('starts the timer on the phase') { mock(timer).on(phase, []); sut.run([]) }

  context 'with a phase and a flag' do
    let(:label) { 'break' }
    let(:flags) { %w[-sound] }
    let(:sound) { false }

    before do
      mock(Dude::Pomo::Alert).new(sound: false, msg: true) { alert }
      mock(timer).on(phase, %w[-sound])
    end

    it('starts the break with the flag') { sut.run(%w[-sound break]) }
  end

  context 'with an unknown word' do
    let(:unknown) { 'gecko' }

    before { dont_allow(timer).on(anything, anything) }

    it 'aborts with the error of the order' do
      expect { sut.run(%w[gecko]) }
        .to output("ERROR: text\n").to_stderr.and raise_error(SystemExit)
    end

    it('starts nothing') do
      expect { sut.run(%w[gecko]) }
        .to output.to_stderr.and raise_error(SystemExit)
    end
  end
end
