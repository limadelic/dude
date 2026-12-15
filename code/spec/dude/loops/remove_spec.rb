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
  let(:sut) { described_class.new(rows) }

  before do
    stub(sut).system { |*args| sent << args; true }
  end

  def argv(session, id)
    text = "run CronDelete with id #{id}"
    ['zsh', '-ic', 'azor "$1" "$2"', 'azor', session, text]
  end

  describe 'rm 1 3' do
    it 'sends the azor argv for each row in order' do
      sut.call([1, 3])
      expect(sent).to eq([argv('nag', '146042a8'), argv('sancho', 'd3d3d3d3')])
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
