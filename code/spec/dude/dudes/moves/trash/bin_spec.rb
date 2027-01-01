require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/trash/bin'

module Dude
  module Dudes
    module Moves
      describe Trash::Bin do
        let(:sut) { described_class.new('otter', 'o1', git) }
        let(:git) { Object.new }
        let(:roster) { Object.new }
        let(:parked) { Object.new }
        let(:trash) { Object.new }
        let(:rows) { Object.new }
        let(:folder) { '/trash/o1' }
        let(:home) { '/fig/.claude/dudes/otter' }
        let(:row) { { 'id' => 'o1', 'type' => 'solo', 'home' => home } }
        let(:off) { { 'id' => 'o1', 'cwd' => '/fig' } }

        def stub_trash(row, home)
          stub(Trash::Out).new('otter', 'o1', row, off, home) { trash }
        end

        before do
          stub(Roster).new { roster }
          stub(Sleep::Parked).new { parked }
          stub(parked).read { { 'otter' => off } }
          stub(roster).row('dudes', 'otter') { row }
          stub(roster).sharers(home) { ['otter'] }
          stub(roster).forks('otter') { [] }
          stub(git).tracked?(home) { false }
          stub(Trash::Rows).new { rows }
          stub(rows).folder('o1') { folder }
        end

        describe '#call' do
          context 'when the home is his own' do
            before do
              stub_trash(row, home)
              mock(trash).put.ordered
              mock(roster).drop('dudes', 'otter').ordered
              mock(parked).forget('otter').ordered
            end

            it('trashes the dude, then drops its rows') { sut.call }
          end

          context 'when the dude has no row' do
            let(:row) { nil }

            before do
              stub_trash({ 'id' => 'o1', 'type' => 'solo' }, nil)
              mock(trash).put
              mock(roster).drop('dudes', 'otter')
              mock(parked).forget('otter')
            end

            it('trashes the dude with the row of its id') { sut.call }
          end

          context 'when a sharer has the home too' do
            before do
              stub(roster).sharers(home) { ['otter', 'fig'] }
              stub_trash(row, nil)
              mock(trash).put
              mock(roster).drop('dudes', 'otter')
              mock(parked).forget('otter')
            end

            it('keeps the home where it is') { sut.call }
          end

          context 'when git tracks files in the home' do
            before do
              stub(git).tracked?(home) { true }
              stub_trash(row, nil)
              mock(trash).put
              mock(roster).drop('dudes', 'otter')
              mock(parked).forget('otter')
            end

            it('keeps the home where git has files') { sut.call }
          end

          context 'when the home is of the old form' do
            let(:home) { '/fig/.claude/silos/otter' }

            before do
              stub_trash(row, nil)
              mock(trash).put
              mock(roster).drop('dudes', 'otter')
              mock(parked).forget('otter')
            end

            it('keeps the old home where it is') { sut.call }
          end

          context 'when the dude has a live fork' do
            let(:stay) { Object.new }

            before do
              stub(roster).forks('otter') { [{ 'fork' => 'kit' }] }
              stub_trash(row, home)
              stub(Trash::Stay).new('otter', home, folder) { stay }
              mock(trash).put.ordered
              mock(stay).call.ordered
              mock(roster).drop('dudes', 'otter').ordered
              mock(parked).forget('otter')
            end

            it('trashes, stays the local, then drops') { sut.call }
          end
        end

        describe 'a fork' do
          let(:sut) { described_class.new('otter ⑂ kit', 'o1', git) }
          let(:fork) { { 'id' => 'o1', 'type' => 'solo' } }
          let(:local) { Object.new }

          before do
            stub(roster).row('dudes', 'otter ⑂ kit') { fork }
            stub(roster).forks('otter ⑂ kit') { [] }
            stub(Trash::Out).new('otter ⑂ kit', 'o1', fork, nil, nil) { trash }
            stub(trash).put
            stub(roster).drop('dudes', 'otter ⑂ kit')
            stub(parked).forget('otter ⑂ kit')
            stub(Trash::Fork::Local).new('otter ⑂ kit') { local }
            mock(local).take(folder)
          end

          it('takes the local of the fork to the trash') { sut.call }
        end
      end
    end
  end
end
