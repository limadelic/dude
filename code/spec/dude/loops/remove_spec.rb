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
  let(:delivered) { true }
  let(:sut) { described_class.new(rows) }

  before do
    stub(sut).deliver { |name, text| sent << [name, text]; delivered }
  end

  def message(id)
    "run CronDelete with id #{id}. Answer only ."
  end

  describe 'rm 1 3' do
    it 'sends a CronDelete to each row session in order and prints each row' do
      lines = ['sent 1  nag  ping', 'sent 3  sancho  check']
      expect(sut.call([1, 3])).to eq(lines)
      expect(sent).to eq(
        [
          ['nag', message('146042a8')],
          ['sancho', message('d3d3d3d3')]
        ]
      )
    end
  end

  describe 'rm 1 9' do
    it 'sends nothing and names the unknown row' do
      error = 'loops error: no loop 9'
      expect { sut.call([1, 9]) }.to raise_error(described_class::Error, error)
      expect(sent).to eq([])
    end
  end

  describe 'rm 1 3 when azor fails on row 1' do
    let(:delivered) { false }

    it 'stops at the first failure and names the row' do
      error = 'loops error: azor failed for 1'
      expect { sut.call([1, 3]) }.to raise_error(described_class::Error, error)
      expect(sent).to eq([['nag', message('146042a8')]])
    end
  end

  describe 'the delivery seam' do
    it 'runs azor with the session name and text as positional args' do
      seam = described_class.new(rows)
      argv = []
      stub(seam).system { |*args| argv << args; true }
      text = message('146042a8')

      expect(seam.send(:deliver, 'nag', text)).to eq(true)
      expected = ['zsh', '-ic', 'azor "$1" "$2"', 'azor', 'nag', text]
      expect(argv).to eq([expected])
    end
  end
end
