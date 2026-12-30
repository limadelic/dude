require_relative '../../../../../spec_helper'
require 'dude/interface/commands/acts/move_command'

module Dude
  module Interface
    module Commands
      module Acts
        describe MoveCommand do
          let(:sut) do
            described_class.new(%w[@ reed mv pine dom plum], nil, crew)
          end
          let(:crew) { Object.new }

          before do
            stub(crew).dudes { ['reed'] }
            stub(crew).free!(['reed'], 'pine') { raise Refusal, 'pine is in' }
            stub(crew).check(['reed'], 'plum') { raise Refusal, 'reed is off' }
          end

          describe 'a taken name for a dude that is off' do
            before { stub(crew).open!('plum') }

            it 'tells of the name' do
              expect { sut.call }.to raise_error(Refusal, 'pine is in')
            end
          end

          describe 'a taken name in an unknown dom' do
            before { stub(crew).open!('plum') { raise Refusal, 'no plum' } }

            it 'tells of the dom' do
              expect { sut.call }.to raise_error(Refusal, 'no plum')
            end
          end
        end
      end
    end
  end
end
