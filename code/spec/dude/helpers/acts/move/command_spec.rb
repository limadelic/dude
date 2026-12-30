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

      describe MoveCommand, 'rename' do
        let(:sut) { described_class.new(%w[@ otter mv crow], :rows, crew) }
        let(:crew) { Object.new }
        let(:dude) { Dudes::Moves::MoveTarget.new('otter ⑂ dew', 'd1', 'fig') }

        before do
          stub(crew).known?('crow') { false }
          stub(crew).dudes { [dude] }
          stub(crew).free!([dude], 'crow')
          stub(crew).takeover
          stub(crew).rename([dude], 'crow')
        end

        context 'when the dude is a fork' do
          before do
            stub(crew).fork?(dude) { true }
            mock(crew).rehome(dude, 'crow', 'fig')
          end

          it('rehomes the fork in its dom') { sut.call }
        end

        context 'when the dude is a core' do
          before do
            stub(crew).fork?(dude) { false }
            dont_allow(crew).rehome
          end

          it('leaves the core where it is') { sut.call }
        end
      end
    end
  end
end
