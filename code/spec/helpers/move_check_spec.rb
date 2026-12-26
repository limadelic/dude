require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/move_check'

describe Dude::Helpers::MoveCheck do
  let(:registry) { Struct.new(:roster).new(roster) }
  let(:roster) do
    {
      'reed' => { 'id' => 'r1', 'dom' => 'fig' },
      'crow' => { 'id' => 'c1', 'dom' => 'fig', 'parent' => 'reed' },
      'wren' => {
        'id' => 'w1', 'dom' => 'fig', 'parent' => 'reed', 'removed' => true
      },
      'owl' => { 'id' => 'o1', 'dom' => 'oak', 'parent' => 'reed' }
    }
  end
  let(:sut) { described_class.new(registry, 'plum', %w[@ reed mv plum]) }

  it 'lists the forks of a dude in its dom' do
    names = sut.forks(Dude::Helpers::MoveTarget.new('reed', 'r1', 'fig'))
    expect(names.map(&:name)).to eq(['crow'])
  end
end
