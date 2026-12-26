require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/rename/steps'

describe Dude::Dudes::Moves::Rename::Steps do
  include RR::DSL

  let(:sut) { described_class.new(folder) }
  let(:folder) { Object.new }
  let(:parked) { Object.new }
  let(:writer) { Object.new }
  let(:first_leg) { Object.new }
  let(:second_leg) { Object.new }
  let(:names) { { 'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew' } }
  let(:homes) { { '/h/otter' => '/h/wren' } }
  let(:agents) { { 'otter' => 'wren' } }
  let(:moves) do
    [
      [:park, names, homes, agents],
      [:session, 'o1', 'wren', homes, agents],
      [:session, 'd1', 'wren ⑂ dew', homes, agents],
      [:roster, names, homes],
      [:folder]
    ]
  end

  before do
    mock(Dude::Dudes::Sleep::Parked).new { parked }.ordered
    mock(parked).rename(names, homes, agents).ordered
    mock(Dude::Dudes::Moves::SessionRename)
      .new('o1', 'wren', homes, agents) { first_leg }.ordered
    mock(first_leg).call.ordered
    mock(Dude::Dudes::Moves::SessionRename)
      .new('d1', 'wren ⑂ dew', homes, agents) { second_leg }.ordered
    mock(second_leg).call.ordered
    mock(Dude::Dudes::Roster).new { writer }.ordered
    mock(writer).rename(names, homes).ordered
    mock(folder).call.ordered
  end

  it('plays park, sessions, roster and folder in order') { sut.play(moves) }
end
