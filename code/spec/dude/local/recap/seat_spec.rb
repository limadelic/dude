require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/seat'

module Dude
  module Local
    module Recap
      describe Seat do
        let(:sut) { described_class.new('new', claude: '/fig', roster: roster) }
        let(:roster) { Object.new }
        let(:current) { Object.new }
        let(:previous) { Object.new }
        let(:row) { { 'id' => 'old' } }
        let(:files) { Object.new }

        before do
          stub(Claude::Session).new('new', '/fig') { current }
          stub(Claude::Session).new('old', '/fig') { previous }
          stub(Dudes::Moves::Trash::Fork::Notes).new('silo') { files }
          stub(files).rename
          stub(current).name { 'silo' }
          stub(roster).row('dudes', 'silo') { row }
        end

        describe '#call' do
          after { sut.call }

          context 'when the session is not live' do
            before { stub(previous).live? { false } }

            context 'when the row has the id of a session that is gone' do
              before { mock(files).rename('old', 'new').ordered }

              it { mock(roster).reseat('dudes', 'silo', 'new').ordered }
            end

            context 'when the row has no id' do
              let(:row) { {} }

              before do
                stub(Claude::Session).new(nil, '/fig') { previous }
                dont_allow(files).rename
              end

              it('sets the id') { mock(roster).reseat('dudes', 'silo', 'new') }
            end

            context 'when the row has the id of this session' do
              let(:row) { { 'id' => 'new' } }

              before { dont_allow(roster).reseat.with_any_args }

              it('changes nothing') { sut.call }
            end

            context 'when the row is removed' do
              let(:row) { { 'id' => 'old', 'removed' => true } }

              before { dont_allow(roster).reseat.with_any_args }

              it('changes nothing') { sut.call }
            end

            context 'when there is no row' do
              let(:row) { nil }

              before { dont_allow(roster).reseat.with_any_args }

              it('changes nothing') { sut.call }
            end
          end

          context 'when the row has the id of a session that is live' do
            before do
              stub(previous).live? { true }
              dont_allow(roster).reseat.with_any_args
            end

            it('changes nothing') { sut.call }
          end
        end
      end
    end
  end
end
