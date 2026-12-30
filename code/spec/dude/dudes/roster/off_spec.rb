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

      context 'when a session is not off' do
        it('says it is not off') { expect(sut.off?('sid')).to be false }
      end

      context 'when it checks many sessions' do
        before { mock(store).read { {} }.once }

        it('reads the roster one time') { 2.times { sut.off?('sid') } }
      end
    end
  end
end
