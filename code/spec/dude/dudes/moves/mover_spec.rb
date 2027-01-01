require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/mover'
require_relative '../../../../lib/dude/dudes/moves/move_target'
require_relative '../../../../lib/dude/claude/cli'

module Dude
  module Dudes
    module Moves
      describe Mover do
        let(:sut) { described_class.new('plum', registry, **roles) }
        let(:roles) do
          { jobs: jobs, roster: roster, homes: Relocate::Dom }
        end
        let(:registry) { Object.new }
        let(:jobs) { Object.new }
        let(:job) { Object.new }
        let(:roster) { Object.new }
        let(:wren) { MoveTarget.new('wren', 'w1', 'fig') }
        let(:rows) { { 'wren' => { 'id' => 'w1' } } }

        before do
          stub(registry).roster { rows }
          stub(jobs).new('plum', 'wren', id: 'w1') { job }
          stub(job).live? { true }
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
              mock(Relocate::Dom).move(wren, 'plum').ordered
            end

            it('moves the job, the row, then the home') { sut.move(wren) }
          end

          it_behaves_like 'a move with a row'

          context 'with the roles of a real move' do
            let(:roles) { {} }

            before do
              stub(Dom::Jobs::Move).new('plum', 'wren', id: 'w1') { job }
              stub(Roster).new { roster }
            end

            it_behaves_like 'a move with a row'
          end

          context 'when the dude is live with no row' do
            let(:rows) { {} }

            before do
              mock(job).call.ordered
              mock(Relocate::Dom).move(wren, 'plum').ordered
              dont_allow(roster).move
            end

            it('writes no row') { sut.move(wren) }
          end

          context 'when the dude is off with no job' do
            before do
              stub(job).live? { false }
              dont_allow(job).call
              mock(roster).move('dudes', 'wren', 'plum').ordered
              mock(Relocate::Dom).move(wren, 'plum').ordered
            end

            it('moves the row and the home, no job') { sut.move(wren) }
          end
        end
      end
    end
  end
end
