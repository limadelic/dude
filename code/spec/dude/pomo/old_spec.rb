require_relative '../../spec_helper'
require 'dude/pomo/old'

describe Dude::Pomo::Old do
  include RR::DSL

  let(:state) { Object.new }
  let(:sut) { described_class.new(state: state) }
  let(:pid) { 123 }
  let(:ps) { ['ps', '-p', '123', '-o', 'pgid=,command='] }
  let(:ps_out) { "123 dude pomo timer\n" }

  before do
    stub(state).locked_pid { pid }
    stub(Dude::Child).capture2(*ps) { [ps_out, nil] }
  end

  context 'with a timer that leads its own group' do
    it 'terms the group' do
      mock(Process).kill('TERM', -123)
      sut.stop
    end
  end

  context 'with a timer in another group' do
    let(:ps_out) { "456 dude pomo timer\n" }

    it 'terms only the pid' do
      mock(Process).kill('TERM', 123)
      sut.stop
    end
  end

  context 'with a timer in our own group' do
    before { stub(Process).getpgrp { 123 } }

    it 'terms only the pid' do
      mock(Process).kill('TERM', 123)
      sut.stop
    end
  end

  context 'with a timer.sh' do
    let(:ps_out) { "456 sh timer.sh\n" }

    it 'terms the pid the same way' do
      mock(Process).kill('TERM', 123)
      sut.stop
    end
  end

  context 'with a dead pid' do
    let(:ps_out) { '' }

    it 'sends nothing' do
      dont_allow(Process).kill
      sut.stop
    end
  end

  context 'with another program on the pid' do
    let(:ps_out) { "123 sleep 600\n" }

    it 'sends nothing' do
      dont_allow(Process).kill
      sut.stop
    end
  end

  context 'with no pid in the lock' do
    let(:pid) { nil }

    it 'sends nothing' do
      dont_allow(Process).kill
      sut.stop
    end
  end

  context 'with pid 1 in the lock' do
    let(:pid) { 1 }

    it 'sends nothing' do
      dont_allow(Process).kill
      sut.stop
    end
  end

  context 'with a negative number in the lock' do
    let(:pid) { -5 }

    it 'sends nothing' do
      dont_allow(Process).kill
      sut.stop
    end
  end

  context 'when the pid ends before the signal' do
    it 'takes no error' do
      mock(Process).kill('TERM', -123) { raise Errno::ESRCH }
      expect { sut.stop }.not_to raise_error
    end
  end
end
