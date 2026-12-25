require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/name_taken'

describe Dude::Dudes::NameTaken do
  include RR::DSL

  let(:sut) { described_class.new(name, registry, live, parked) }
  let(:name) { 'wren' }
  let(:registry) { Object.new }
  let(:roster) { {} }
  let(:removed) { [] }
  let(:live) { [] }
  let(:parked) { Object.new }

  before do
    stub(registry).roster { roster }
    stub(registry).removed { removed }
    stub(parked).read { {} }
  end

  describe '#call' do
    it 'is false when no roster, removed or live row has the name' do
      expect(sut.call).to be(false)
    end

    context 'when another name is in the roster' do
      let(:roster) { { 'otter' => { 'id' => 'o1' } } }

      it 'is false' do
        expect(sut.call).to be(false)
      end
    end

    context 'when the roster has the name' do
      let(:roster) { { 'wren' => { 'id' => 'w1' } } }

      it 'is true' do
        expect(sut.call).to be(true)
      end
    end

    context 'when a removed dude has the name' do
      let(:removed) { ['wren'] }

      it 'is true' do
        expect(sut.call).to be(true)
      end
    end

    context 'when a live session has the name' do
      let(:live) { [{ 'name' => 'wren', 'sessionId' => 'w1' }] }

      it 'is true' do
        expect(sut.call).to be(true)
      end
    end

    context 'when the parked rows have the name' do
      before { stub(parked).read { { 'wren' => { 'id' => 'w1' } } } }

      it 'is true' do
        expect(sut.call).to be(true)
      end
    end
  end
end
