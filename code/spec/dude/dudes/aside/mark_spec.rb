require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster'

module Dude
  module Dudes
    describe Roster, '#mark_was of a removed dude' do
      let(:sut) do
        described_class.new('/fig', store: store, parents: parents, lock: lock)
      end
      let(:store) { Object.new }
      let(:parents) { Object.new }
      let(:lock) { Object.new }
      let(:row) { { 'id' => 'd1', 'removed' => true } }
      let(:marked) { { 'dudes' => { 'dude1' => row.merge('was' => 'dude') } } }

      before do
        stub(store).read { { 'dudes' => { 'dude1' => row } } }
        stub(lock).hold { |&work| work.call }
        stub(parents).follow { |*_, &work| work.call }
        mock(store).save(marked)
      end

      it('keeps his id and removed') { sut.mark_was('dude1', 'dude') }
    end
  end
end
