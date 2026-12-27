require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster'

describe Dude::Dudes::Roster do
  include RR::DSL

  let(:sut) do
    described_class.new('/fig', store: store, cores: cores, lock: lock)
  end
  let(:store) { Object.new }
  let(:cores) { Object.new }
  let(:lock) { Object.new }
  let(:fig) { { 'id' => 'f1' } }
  let(:oak) { { 'id' => 'o1' } }
  let(:otter) { { 'id' => 'ot1' } }
  let(:data) { { 'silos' => { 'fig' => fig, 'oak' => oak }, 'doms' => {} } }

  context 'when the lock does not run the work' do
    before do
      stub(lock).hold
      stub(store).read { data }
      dont_allow(store).save
    end

    it('saves nothing when a row is removed') { sut.remove('silos', 'fig') }
  end

  context 'when the lock does not run the drop' do
    let(:data) { { 'silos' => { 'fig' => fig }, 'doms' => {} } }

    before do
      stub(lock).hold
      stub(store).read { data }
      dont_allow(store).discard
    end

    it('discards nothing without the lock') { sut.drop('silos', 'fig') }
  end

  context 'when the lock does not run the claim' do
    before do
      stub(lock).hold
      dont_allow(store).read
      dont_allow(store).save
    end

    it('reads nothing when a name is claimed') { sut.claim('silos', 'a', {}) }
  end

  context 'when the lock runs the work' do
    let(:gone) { { 'id' => 'f1', 'removed' => true } }
    let(:removed) do
      { 'silos' => { 'fig' => gone, 'oak' => oak }, 'doms' => {} }
    end

    before do
      stub(lock).hold { |&work| work.call }
      stub(store).read { data }
      stub(cores).follow { |*, &work| work.call }
    end

    after { sut.remove('silos', 'fig') }

    it('saves the removed row') { mock(store).save(removed) }
  end

  context 'when the lock runs the claim' do
    let(:rows) { { 'fig' => fig, 'oak' => oak, 'otter' => otter } }
    let(:added) { { 'silos' => rows, 'doms' => {} } }

    before do
      stub(lock).hold { |&work| work.call }
      stub(store).read { data }
      stub(cores).follow { |*, &work| work.call }
    end

    after { sut.claim('silos', 'otter', otter) }

    it('saves the new row last') { mock(store).save(added) }
  end

  context 'when the row is gone when the lock comes' do
    let(:reads) { [data, { 'silos' => { 'oak' => oak }, 'doms' => {} }] }

    before do
      stub(lock).hold { |&work| work.call }
      stub(store).read { reads.shift }
    end

    after { sut.drop('silos', 'fig') }

    it('saves nothing') { dont_allow(store).save }
    it('discards nothing') { dont_allow(store).discard }
  end

  context 'when the last row is dropped' do
    let(:data) { { 'silos' => { 'fig' => fig }, 'doms' => {} } }

    before do
      stub(lock).hold { |&work| work.call }
      stub(store).read { data }
    end

    after { sut.drop('silos', 'fig') }

    it('discards the file') { mock(store).discard }
  end
end
