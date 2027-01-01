require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/rename/steps'

module Dude
  module Dudes
    module Moves
      describe Rename::Steps do
        let(:sut) { described_class.new(folder) }
        let(:folder) { Object.new }
        let(:parked) { Object.new }
        let(:writer) { Object.new }
        let(:trash) { Object.new }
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
            [:roster, names, homes, {}],
            [:trash, names, homes, agents],
            [:folder]
          ]
        end

        before do
          mock(Sleep::Parked).new { parked }.ordered
          mock(parked).rename(names, homes, agents).ordered
          mock(SessionRename)
            .new('o1', 'wren', homes, agents) { first_leg }.ordered
          mock(first_leg).call.ordered
          mock(SessionRename)
            .new('d1', 'wren ⑂ dew', homes, agents) { second_leg }.ordered
          mock(second_leg).call.ordered
          mock(Roster).new { writer }.ordered
          mock(writer).rename(names, homes, {}).ordered
          mock(Trash::Rows).new { trash }.ordered
          mock(trash).rename(names, Rename::Family, homes, agents).ordered
          mock(folder).call.ordered
        end

        it('plays park, sessions, roster, trash and folder in order') do
          sut.play(moves)
        end
      end
    end
  end
end
