require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/struck'

module Dude
  module Dudes
    describe Roster::Struck do
      let(:sut) { described_class.new(registry) }
      let(:registry) { Object.new }
      let(:roster) { Object.new }
      let(:forks) { {} }

      before do
        stub(registry).removed_rows { forks }
        stub(Roster).new { roster }
      end

      describe '#drop' do
        context 'when the dude has no removed fork' do
          before { mock(roster).drop('dudes', 'walter') }

          it 'drops the dude' do
            sut.drop('walter')
          end
        end

        context 'when the dude has a removed fork' do
          let(:forks) { { 'walter ⑂ dew' => { 'parent' => 'walter' } } }

          before do
            mock(roster).drop('dudes', 'walter ⑂ dew').ordered
            mock(roster).drop('dudes', 'walter').ordered
          end

          it 'drops the fork before the dude' do
            sut.drop('walter')
          end
        end

        context 'when a removed fork belongs to another dude' do
          let(:forks) { { 'reed ⑂ dew' => { 'parent' => 'reed' } } }

          before do
            mock(roster).drop('dudes', 'walter')
            dont_allow(roster).drop('dudes', 'reed ⑂ dew')
          end

          it 'leaves that fork in the roster' do
            sut.drop('walter')
          end
        end
      end
    end
  end
end
