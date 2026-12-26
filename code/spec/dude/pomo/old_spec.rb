require_relative '../../spec_helper'
require 'dude/pomo/old'

describe Dude::Pomo::Old do
  include RR::DSL

  let(:state) { Object.new }
  let(:sut) { described_class.new(state: state) }
  let(:ps) { ['ps', '-p', '123', '-o', 'pgid=,command='] }

  before { stub(state).locked_pid { 123 } }

  it 'terms the group of a timer that leads its own group' do
    stub(Dude::Child).capture2(*ps) { ["123 dude pomo timer\n", nil] }
    mock(Process).kill('TERM', -123)
    sut.stop
  end

  it 'terms only the pid of a timer in another group' do
    stub(Dude::Child).capture2(*ps) { ["456 dude pomo timer\n", nil] }
    mock(Process).kill('TERM', 123)
    sut.stop
  end

  it 'terms only the pid when the pid is in our own group' do
    stub(Dude::Child).capture2(*ps) { ["123 dude pomo timer\n", nil] }
    stub(Process).getpgrp { 123 }
    mock(Process).kill('TERM', 123)
    sut.stop
  end

  it 'terms a timer.sh the same way' do
    stub(Dude::Child).capture2(*ps) { ["456 sh timer.sh\n", nil] }
    mock(Process).kill('TERM', 123)
    sut.stop
  end

  it 'sends nothing when the pid is dead' do
    stub(Dude::Child).capture2(*ps) { ['', nil] }
    dont_allow(Process).kill
    sut.stop
  end

  it 'sends nothing when the pid is another program' do
    stub(Dude::Child).capture2(*ps) { ["123 sleep 600\n", nil] }
    dont_allow(Process).kill
    sut.stop
  end

  it 'sends nothing when the lock holds no pid' do
    stub(state).locked_pid { nil }
    dont_allow(Process).kill
    sut.stop
  end

  it 'sends nothing when the lock holds pid 1' do
    stub(state).locked_pid { 1 }
    dont_allow(Process).kill
    sut.stop
  end

  it 'sends nothing when the lock holds a negative number' do
    stub(state).locked_pid { -5 }
    dont_allow(Process).kill
    sut.stop
  end

  it 'takes no error when the pid ends before the signal' do
    stub(Dude::Child).capture2(*ps) { ["123 dude pomo timer\n", nil] }
    mock(Process).kill('TERM', -123) { raise Errno::ESRCH }
    expect { sut.stop }.not_to raise_error
  end
end
