require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/off'

module Dude
  module Dudes
    describe Roster::Off do
      let(:sut) { described_class.new('path', store: store, lock: lock) }
      let(:store) { Object.new }
      let(:lock) { Object.new }
      let(:data) { {} }

      before do
        stub(lock).hold { |&block| block.call }
        stub(store).read { data }
      end

      context 'when a session is hidden' do
        before { mock(store).save({ 'off' => { 'sid' => 'Maple' } }) }

        it('saves the session as off') { sut.hide('sid', 'Maple') }
      end

      context 'when a session is off' do
        let(:data) { { 'off' => { 'sid' => 'Maple' } } }

        it('says the session is off') { expect(sut.off?('sid')).to be true }
      end

      context 'when a session is shown' do
        let(:data) { { 'off' => { 'sid' => 'Maple' } } }
        before { mock(store).save({ 'off' => {} }) }

        it('takes it off') { expect(sut.show('Maple')).to be true }
      end

      context 'when it lists the names off' do
        let(:data) { { 'off' => { 'sid' => 'Maple' } } }

        it('lists the off names') { expect(sut.names).to eq ['Maple'] }
      end

      context 'when an off session has no name' do
        let(:data) { { 'off' => { 'sid' => nil } } }

        it('lists no name') { expect(sut.names).to eq [] }
      end

      context 'when a session is not off' do
        it('says it is not off') { expect(sut.off?('sid')).to be false }
      end

      context 'when no session has the name' do
        let(:data) { { 'off' => { 'sid' => 'Maple' } } }
        before { dont_allow(store).save }

        it('takes nothing off') { expect(sut.show('Oak')).to be false }
      end

      context 'when the hold does not yield' do
        before do
          stub(lock).hold
          dont_allow(store).read
          dont_allow(store).save
        end

        it('reads and saves in the hold') { sut.show('Maple') }
      end

      context 'when it checks many sessions' do
        before { mock(store).read { {} }.once }

        it('reads the roster one time') { 2.times { sut.off?('sid') } }
      end
    end
  end
end
