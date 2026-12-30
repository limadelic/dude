require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster'

module Dude
  module Dudes
    describe Roster do
      let(:sut) do
        described_class.new('/fig', store: store, parents: parents, lock: lock)
      end
      let(:store) { Object.new }
      let(:parents) { Object.new }
      let(:lock) { Object.new }
      let(:fig) { { 'id' => 'f1' } }
      let(:oak) { { 'id' => 'o1' } }
      let(:otter) { { 'id' => 'ot1' } }
      let(:data) { { 'dudes' => { 'fig' => fig, 'oak' => oak }, 'doms' => {} } }

      def locked_out
        stub(lock).hold
        dont_allow(store).read
        dont_allow(store).save
      end

      def runs_lock
        stub(lock).hold { |&work| work.call }
      end

      def reads_data
        stub(store).read { data }
      end

      def stub_follow
        stub(parents).follow { |*, &work| work.call }
      end

      context 'when the lock does not run the work' do
        before { locked_out }

        it('saves nothing when a row is removed') { sut.remove('dudes', 'fig') }
      end

      context 'when the lock does not run the drop' do
        let(:data) { { 'dudes' => { 'fig' => fig }, 'doms' => {} } }

        before do
          stub(lock).hold
          reads_data
          dont_allow(store).discard
        end

        it('discards nothing without the lock') { sut.drop('dudes', 'fig') }
      end

      context 'when the lock does not run the claim' do
        before { locked_out }

        it('reads nothing when a name is claimed') do
          sut.claim('dudes', 'a', {})
        end
      end

      context 'when the lock runs the work' do
        let(:gone) { { 'id' => 'f1', 'removed' => true } }
        let(:removed) do
          { 'dudes' => { 'fig' => gone, 'oak' => oak }, 'doms' => {} }
        end

        before do
          runs_lock
          reads_data
          stub_follow
        end

        after { sut.remove('dudes', 'fig') }

        it('saves the removed row') { mock(store).save(removed) }
      end

      context 'when the lock runs the claim' do
        let(:rows) { { 'fig' => fig, 'oak' => oak, 'otter' => otter } }
        let(:added) { { 'dudes' => rows, 'doms' => {} } }

        before do
          mock(lock).hold { |&work| work.call }
          reads_data
          stub_follow
        end

        after { sut.claim('dudes', 'otter', otter) }

        it('saves the new row') { mock(store).save(added) }
      end

      context 'when the row is gone when the lock comes' do
        let(:reads) { [data, { 'dudes' => { 'oak' => oak }, 'doms' => {} }] }

        before do
          runs_lock
          stub(store).read { reads.shift }
        end

        after { sut.drop('dudes', 'fig') }

        it('saves nothing') { dont_allow(store).save }
        it('discards nothing') { dont_allow(store).discard }
      end

      context 'when the last row is dropped' do
        let(:data) { { 'dudes' => { 'fig' => fig }, 'doms' => {} } }

        before do
          runs_lock
          reads_data
        end

        after { sut.drop('dudes', 'fig') }

        it('discards the file') { mock(store).discard }
      end
    end
  end
end
