require_relative '../../../../../spec_helper'
require 'dude/interface/commands/acts/move_command'

module Dude
  module Interface
    module Commands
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
          let(:dude) {
            Dudes::Moves::MoveTarget.new('otter ⑂ dew', 'd1', 'fig')
          }
          let(:moved) { Dudes::Moves::MoveTarget.new('crow', 'd1', 'fig') }

          before do
            stub(crew).known?('crow') { false }
            stub(crew).dudes { [dude] }
            stub(crew).free!([dude], 'crow')
            stub(crew).takeover
            stub(crew).rename([dude], 'crow')
            stub(crew).label('fig')
          end

          context 'when the dude is a fork' do
            before do
              stub(crew).fork?(dude) { true }
              mock(crew).rehome(dude, 'crow', 'fig') { moved }
              mock(crew).settle(moved)
            end

            it('rehomes the fork in its dom') { sut.call }
          end

          context 'when the dude is a core' do
            before do
              stub(crew).fork?(dude) { false }
              dont_allow(crew).rehome
              dont_allow(crew).settle
            end

            it('leaves the core where it is') { sut.call }
          end
        end

        describe MoveCommand, 'rename to a fork name' do
          let(:sut) do
            described_class.new(%w[@ otter mv otter ⑂ mist], :rows, crew)
          end
          let(:crew) { Object.new }
          let(:dude) {
            Dudes::Moves::MoveTarget.new('otter ⑂ dew', 'd1', 'fig')
          }

          before do
            stub(crew).known?('otter ⑂ mist') { false }
            stub(crew).dudes { [dude] }
            stub(crew).free!([dude], 'otter ⑂ mist')
            stub(crew).takeover
            stub(crew).rename([dude], 'otter ⑂ mist')
            stub(crew).label('fig')
            stub(crew).fork?(dude) { true }
            dont_allow(crew).rehome
            dont_allow(crew).settle
          end

          it('leaves a fork that stays a fork') { sut.call }
        end

        describe MoveCommand, 'rename of a fork with no dom' do
          let(:sut) { described_class.new(%w[@ otter mv crow], :rows, crew) }
          let(:crew) { Object.new }
          let(:dude) { Dudes::Moves::MoveTarget.new('otter ⑂ dew', 'd1', nil) }
          let(:moved) { Dudes::Moves::MoveTarget.new('crow', 'd1', nil) }

          before do
            stub(crew).known?('crow') { false }
            stub(crew).dudes { [dude] }
            stub(crew).free!([dude], 'crow')
            stub(crew).takeover
            stub(crew).rename([dude], 'crow')
            stub(crew).fork?(dude) { true }
            mock(crew).rehome(dude, 'crow', nil) { moved }
            dont_allow(crew).settle
          end

          it('is not settled') { sut.call }
        end

        describe MoveCommand, 'rename into a dom with no label' do
          let(:sut) do
            described_class.new(%w[@ otter mv crow dom plum], :rows, crew)
          end
          let(:crew) { Object.new }
          let(:dude) do
            Dudes::Moves::MoveTarget.new('otter ⑂ dew', 'd1', 'fig')
          end

          before do
            stub(crew).open!('plum')
            stub(crew).dudes { [dude] }
            stub(crew).label('fig')
            stub(crew).label('plum') { raise Refusal, 'no label for plum' }
            stub(crew).free!([dude], 'crow')
            stub(crew).check([dude], 'plum')
            stub(crew).takeover
            dont_allow(crew).rename
            dont_allow(crew).rehome
            dont_allow(crew).move
          end

          it('writes nothing') { expect { sut.call }.to raise_error(Refusal) }
        end
      end
    end
  end
end
