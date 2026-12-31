require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/struck'
require_relative '../../../../lib/dude/dudes/moves/trash/bin'

module Dude
  module Dudes
    describe Roster::Struck do
      let(:sut) { described_class.new(registry) }
      let(:registry) { Object.new }
      let(:bin) { Object.new }
      let(:forks) { {} }

      before do
        stub(registry).removed_rows { forks }
        stub(bin).call
      end

      describe '#drop' do
        context 'when the dude has no removed fork' do
          before { mock(Moves::Trash::Bin).new('walter', nil) { bin } }

          it('trashes the dude') { sut.drop('walter') }
        end

        context 'when the dude has a removed fork' do
          let(:forks) { { 'walter ⑂ dew' => { 'parent' => 'walter' } } }

          before do
            mock(Moves::Trash::Bin).new('walter ⑂ dew', nil).ordered { bin }
            mock(Moves::Trash::Bin).new('walter', nil).ordered { bin }
          end

          it('trashes the fork before the dude') { sut.drop('walter') }
        end

        context 'when a removed fork belongs to another dude' do
          let(:forks) { { 'reed ⑂ dew' => { 'parent' => 'reed' } } }

          before do
            mock(Moves::Trash::Bin).new('walter', nil) { bin }
            dont_allow(Moves::Trash::Bin).new('reed ⑂ dew', nil)
          end

          it('leaves that fork in the roster') { sut.drop('walter') }
        end
      end
    end
  end
end
