require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/list'

describe Dude::Dom::List do
  include RR::DSL

  let(:sut) { described_class.new(store, silos) }
  let(:store) { Object.new }
  let(:silos) { Object.new }
  let(:doms) do
    [
      { 'name' => 'dude', 'label' => '~/dom/dude🎳' },
      { 'name' => 'rec', 'label' => '~/dom/rec🔴' }
    ]
  end
  let(:counts) { { 'dude' => 6, 'rec' => 27 } }

  before do
    stub(store).load { doms }
    stub(silos).counts { counts }
  end

  describe '#call' do
    it 'prints the emoji, name and row count of each dom in silos.json order' do
      expect(sut.call).to eq("🎳 dude  6\n🔴 rec  27")
    end

    context 'when a dom has no rows' do
      let(:counts) { { 'dude' => 6, 'rec' => 0 } }

      it 'prints a zero count for it' do
        expect(sut.call).to eq("🎳 dude 6\n🔴 rec  0")
      end
    end

    context 'when a dom has no label' do
      let(:doms) { [{ 'name' => 'dude' }] }
      let(:counts) { { 'dude' => 3 } }

      it 'prints the name without a leading space' do
        expect(sut.call).to eq('dude 3')
      end
    end

    context 'when the selection keeps one dom' do
      let(:sut) { described_class.new(store, silos, selection) }
      let(:selection) { Object.new }

      before do
        stub(selection).keep?('dude') { false }
        stub(selection).keep?('rec') { true }
      end

      it 'prints only the kept dom, with widths of its row' do
        expect(sut.call).to eq('🔴 rec 27')
      end
    end

    context 'when the selection keeps no dom' do
      let(:sut) { described_class.new(store, silos, selection) }
      let(:selection) { Object.new }

      before do
        stub(selection).keep?('dude') { false }
        stub(selection).keep?('rec') { false }
      end

      it 'prints nothing' do
        expect(sut.call).to eq('')
      end
    end
  end
end
