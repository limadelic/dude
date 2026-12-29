require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/helpers/acts/mover'
require_relative '../../../../../lib/dude/helpers/target/move_target'
require_relative '../../../../../lib/dude/dudes/claude'

module Dude
  module Helpers
    module Acts
      describe Mover do
        let(:sut) { described_class.new('plum', registry, **roles) }
        let(:roles) { { jobs: jobs, roster: roster, homes: homes } }
        let(:registry) { Object.new }
        let(:jobs) { Object.new }
        let(:job) { Object.new }
        let(:roster) { Object.new }
        let(:homes) { Object.new }
        let(:wren) { Target::MoveTarget.new('wren', 'w1', 'fig') }
        let(:rows) { { 'wren' => { 'id' => 'w1' } } }

        before do
          stub(registry).roster { rows }
          stub(jobs).new('plum', 'wren') { job }
        end

        describe '#check' do
          before { mock(job).check }

          it('checks the job and moves nothing') { sut.check(wren) }
        end

        describe '#move' do
          shared_examples 'a move with a row' do
            before do
              mock(job).call.ordered
              mock(roster).move('dudes', 'wren', 'plum').ordered
              mock(homes).move(wren, 'plum').ordered
            end

            it('moves the job, the row, then the home') { sut.move(wren) }
          end

          it_behaves_like 'a move with a row'

          context 'with the roles of a real move' do
            let(:roles) { {} }
            let(:homes) { Dudes::Moves::Relocate::Dom }

            before do
              stub(Dom::Jobs::Move).new('plum', 'wren') { job }
              stub(Dudes::Roster).new { roster }
            end

            it_behaves_like 'a move with a row'
          end

          context 'when the dude is live with no row' do
            let(:rows) { {} }

            before do
              mock(job).call.ordered
              mock(homes).move(wren, 'plum').ordered
              dont_allow(roster).move
            end

            it('writes no row') { sut.move(wren) }
          end
        end
      end
    end
  end
end
