require_relative '../../spec_helper'
require_relative '../../../lib/dude/loops/remove'

describe Dude::Loops::Remove do
  include RR::DSL

  let(:rows) do
    [
      ['nag', 'Every 10 minutes', 'ping', '146042a8', 'one'],
      ['silo', 'At 07 minutes past the hour', 'beat', 'c7e638ea', 'two'],
      ['sancho', 'Every hour', 'check', 'd3d3d3d3', 'three']
    ]
  end
  let(:sent) { [] }
  let(:message) { Object.new }
  let(:sut) { described_class.new(rows) }
  let(:expected) do
    [
      ['nag', 'run CronDelete with id 146042a8'],
      ['sancho', 'run CronDelete with id d3d3d3d3']
    ]
  end

  before do
    stub(Dude::Silo::Message).new { |name, text| sent << [name, text]; message }
    stub(message).call
  end

  describe 'rm 1 3' do
    it 'makes a message for each row in order' do
      sut.call([1, 3])
      expect(sent).to eq(expected)
    end
  end

  describe 'rm 1 9' do
    it 'raises and sends nothing' do
      error = 'loops error: no loop 9'
      expect { sut.call([1, 9]) }.to raise_error(described_class::Error, error)
      expect(sent).to eq([])
    end
  end

  describe 'rm 0' do
    it 'raises and sends nothing' do
      error = 'loops error: no loop 0'
      expect { sut.call([0]) }.to raise_error(described_class::Error, error)
      expect(sent).to eq([])
    end
  end
end
