require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/helpers/acts/move_command'

module Dude
  module Helpers
    module Acts
      describe MoveCommand do
        let(:sut) { described_class.new(words, :rows) }
        let(:words) { %w[@ reed mv dom plum] }
        let(:crew) { Object.new }

        before do
          mock(Kit).new(words) { :kit }
          mock(Crew).new(:rows, :kit) { crew }
          mock(crew).open!('plum') { raise Refusal, 'plum is removed' }
        end

        it 'gives the words and the roster to its crew' do
          expect { sut.call }.to raise_error(Refusal, /plum is removed/)
        end
      end
    end
  end
end
