require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/helpers/acts/family'

module Dude
  module Helpers
    module Acts
      describe Family do
        let(:sut) { described_class.new('plum', registry, mover) }
        let(:registry) { Object.new }
        let(:mover) { Object.new }
        let(:reed) { Target::MoveTarget.new('reed', 'r1', 'fig') }
        let(:roster) do
          {
            'reed' => { 'id' => 'r1', 'dom' => 'fig' },
            'crow' => { 'id' => 'c1', 'dom' => 'fig', 'parent' => 'reed' },
            'wren' => {
              'id' => 'w1', 'dom' => 'fig', 'parent' => 'reed',
              'removed' => true
            },
            'owl' => { 'id' => 'o1', 'dom' => 'oak', 'parent' => 'reed' },
            'tern' => { 'id' => 't1', 'parent' => 'reed', 'fork' => 'tern' }
          }
        end

        before { stub(registry).roster { roster } }

        it(
          'lists the forks of a dude in its dom, with a fork that has no dom'
        ) do
          expect(sut.forks(reed).map(&:name)).to eq(%w[crow wren tern])
        end

        describe 'a dude in the dom already' do
          let(:dude) { Target::MoveTarget.new('pine', 'p1', 'plum') }

          before { dont_allow(mover).check }

          it('is not checked') { sut.check(dude) }
        end

        describe 'a fork that is its own parent' do
          let(:roster) do
            { 'reed' => { 'id' => 'r1', 'dom' => 'fig', 'parent' => 'reed' } }
          end

          before { mock(mover).check(reed).once }

          it('is checked once') { sut.check(reed) }
        end

        describe 'a fork that cannot move' do
          before do
            stub(mover).check do |dude|
              raise 'crow is off' if dude.name == 'crow'
            end
          end

          it 'raises for the fork' do
            expect { sut.check(reed) }.to raise_error('crow is off')
          end
        end
      end
    end
  end
end
