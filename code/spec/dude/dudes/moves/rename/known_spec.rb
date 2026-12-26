require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/rename/known'

describe Dude::Dudes::Moves::Rename::Known do
  include RR::DSL

  let(:sut) { described_class.new(registry) }
  let(:registry) { Object.new }
  let(:retired) { Object.new }
  let(:source) { Object.new }
  let(:lookup) { Object.new }
  let(:check) { Object.new }
  let(:rest) { [{ 'name' => 'dew', 'sessionId' => 'd9' }] }
  let(:rows) { { 'otter' => { 'id' => 'o1' } } }
  let(:live) do
    [
      { 'name' => 'otter', 'sessionId' => 'o9' },
      { 'name' => 'dew', 'sessionId' => 'd9' }
    ]
  end

  before do
    stub(registry).retired { retired }
    stub(Dude::Loops::Agents).new { source }
  end

  describe 'the reads' do
    before do
      mock(retired).known_rows { rows }
      mock(source).rows('--all') { live }
    end

    it('has the known rows and the live rows, read once each') do
      expect([sut.rows, sut.live]).to eq([rows, live])
    end
  end

  describe 'the stubbed reads, not counted' do
    before do
      stub(retired).known_rows { rows }
      stub(source).rows('--all') { live }
    end

    describe '#id' do
      context 'when the row is removed' do
        let(:rows) { { 'fern' => { 'id' => 'f1', 'removed' => true } } }

        before { dont_allow(Dude::Helpers::Lookup).new }

        it('is the id of the row') { expect(sut.id('fern')).to eq('f1') }
      end

      context 'when the dude is live' do
        let(:rows) { { 'wren' => { 'id' => 'w1' } } }

        before do
          mock(Dude::Helpers::Lookup).new(live) { lookup }
          mock(lookup).id('wren', { 'id' => 'w1' }) { 'w9' }
        end

        it('is the live lookup id') { expect(sut.id('wren')).to eq('w9') }
      end

      context 'when the name has no row' do
        before do
          mock(Dude::Helpers::Lookup).new(live) { lookup }
          mock(lookup).id('fern', {}) { 'f9' }
        end

        it('is the lookup id, no row') { expect(sut.id('fern')).to eq('f9') }
      end
    end

    describe '#taken?' do
      before do
        stub(Dude::Helpers::Lookup).new(live) { lookup }
        stub(lookup).id('otter', { 'id' => 'o1' }) { 'o9' }
        mock(Dude::Dudes::Birth::NameTaken)
          .new('wren', registry, rest) { check }
      end

      context 'when the name is in use' do
        before { mock(check).call { true } }

        it('is true') { expect(sut.taken?('wren', 'otter')).to be true }
      end

      context 'when the name is free' do
        before { mock(check).call { false } }

        it('is false') { expect(sut.taken?('wren', 'otter')).to be false }
      end
    end
  end
end
