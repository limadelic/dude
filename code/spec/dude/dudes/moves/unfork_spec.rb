require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/unfork'

module Dude
  module Dudes
    module Moves
      describe Unfork do
        let(:sut) { described_class.new('wren', 'pine', nil, registry) }
        let(:registry) { Object.new }
        let(:roster) { Object.new }

        before do
          stub(registry).roster do
            { 'wren' => { 'parent' => 'otter', 'fork' => 'dew' } }
          end
          mock(Roster).new { roster }
          mock(roster).unfork('dudes', 'pine', nil)
          dont_allow(Files).mv
        end

        it('frees the row with no home and moves no file') { sut.call }
      end
    end
  end
end
