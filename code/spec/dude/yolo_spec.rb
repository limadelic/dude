require_relative '../spec_helper'
require 'dude/yolo'

describe Dude::Yolo do
  include RR::DSL

  let(:sut) { described_class.new }

  describe '#agents' do
    it 'runs claude agents with the skip flag' do
      mock(sut).system(
        'claude', 'agents', '--dangerously-skip-permissions'
      ) { true }
      sut.agents
    end

    it 'passes the args after the skip flag' do
      mock(sut).system(
        'claude', 'agents', '--dangerously-skip-permissions', '--model', 'opus'
      ) { true }
      sut.agents('--model', 'opus')
    end
  end
end
