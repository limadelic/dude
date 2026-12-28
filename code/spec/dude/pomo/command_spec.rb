require_relative '../../spec_helper'
require 'dude/pomo/command'

describe Dude::Pomo::Command do
  include RR::DSL

  let(:timer) { Object.new }
  let(:alert) { Object.new }
  let(:phase) { Object.new }
  let(:sut) { described_class.new }

  before do
    stub(Dude::Pomo::Phase).named(anything) { phase }
    stub(Dude::Pomo::Alert).new(anything) { alert }
    stub(Dude::Pomo::Timer).new(alert: alert) { timer }
    stub(timer).on { nil }
  end

  context 'with no words' do
    before { mock(timer).on(phase, []) }

    it('starts the timer on the phase of the order') { sut.run([]) }
  end

  context 'with a phase and a flag' do
    before { mock(timer).on(phase, %w[-sound]) }

    it('starts the timer with the flags') { sut.run(%w[-sound break]) }
  end

  context 'with a flag' do
    before { mock(Dude::Pomo::Alert).new(%w[-sound]) { alert } }

    it('gives the flags to the alert') { sut.run(%w[-sound]) }
  end

  context 'with an unknown word' do
    let(:error) { /failed: pomo does not know gecko/ }

    before { dont_allow(timer).on(anything, anything) }

    def run
      sut.run(%w[gecko])
    end

    it('aborts with the error of the order') do
      expect { run }.to output(error).to_stderr.and raise_error(SystemExit)
    end

    it('starts nothing') do
      expect { run }.to output.to_stderr.and raise_error(SystemExit)
    end
  end
end
