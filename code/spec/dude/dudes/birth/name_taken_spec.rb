require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/name_taken'

describe Dude::Dudes::Birth::NameTaken do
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

    context 'when a fork of the name is in the roster' do
      let(:name) { 'wren ⑂ dew' }
      let(:roster) { { 'wren ⑂ dew' => { 'id' => 'x1' } } }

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

    context 'when the default parked list has the name' do
      let(:sut) { described_class.new(name, registry, live) }
      let(:fallback) { Object.new }

      before do
        stub(Dude::Dudes::Sleep::Parked).new.with_no_args { fallback }
        stub(fallback).read { { 'wren' => { 'id' => 'w1' } } }
      end

      it('is true') { expect(sut.call).to be(true) }
    end

    context 'when a live row has no name' do
      let(:live) { [{ 'id' => 'h1', 'name' => nil, 'sessionId' => 'h1' }] }

      it 'is false' do
        expect(sut.call).to be(false)
      end
    end

    context 'when only another case of the name is in the roster' do
      let(:name) { 'WREN' }
      let(:roster) { { 'wren' => { 'id' => 'w1' } } }

      it 'is false, so mv stays exact' do
        expect(sut.call).to be(false)
      end
    end
  end

  describe '#stored' do
    context 'when another case of the name is in the roster' do
      let(:name) { 'WREN' }
      let(:roster) { { 'wren' => { 'id' => 'w1' } } }

      it 'is the stored name' do
        expect(sut.stored).to eq('wren')
      end
    end

    context 'when another case of the name is a live row' do
      let(:name) { 'Wren' }
      let(:live) { [{ 'name' => 'wren', 'sessionId' => 'w1' }] }

      it 'is the stored name' do
        expect(sut.stored).to eq('wren')
      end
    end

    context 'when a live row has no name' do
      let(:name) { 'Wren' }
      let(:live) { [{ 'id' => 'h1', 'name' => nil, 'sessionId' => 'h1' }] }

      it 'is nil' do
        expect(sut.stored).to be_nil
      end
    end

    context 'when the exact name is in the roster' do
      let(:roster) { { 'wren' => { 'id' => 'w1' } } }

      it 'is nil' do
        expect(sut.stored).to be_nil
      end
    end

    context 'when a free name is given' do
      let(:roster) { { 'otter' => { 'id' => 'o1' } } }

      it 'is nil' do
        expect(sut.stored).to be_nil
      end
    end
  end
end
