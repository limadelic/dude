require_relative '../../spec_helper'
require 'dude/pomo/command'

describe Dude::Pomo::Command do
  include RR::DSL

  let(:timer) { Object.new }
  let(:sut) { described_class.new }

  before { stub(Dude::Pomo::Timer).new { timer } }

  it 'starts the work phase with no word' do
    mock(timer).on(anything) { |phase| expect(phase.label).to eq('work') }
    sut.run([])
  end

  it 'starts the long break for the two words long break' do
    mock(timer).on(anything) { |phase| expect(phase.label).to eq('long break') }
    sut.run(%w[long break])
  end

  it 'aborts on an unknown word' do
    expect { sut.run(['sideways']) }.to raise_error(SystemExit)
  end
end
