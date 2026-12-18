require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/don_name'

describe Dude::Dom::DonName do
  include RR::DSL

  let(:sut) { described_class.new('zoo', '~/dom/zoo🦁', registry) }
  let(:registry) { Object.new }
  let(:don) { Object.new }
  let(:marks) { {} }
  let(:roster) { {} }
  let(:claimed) { nil }

  before do
    stub(registry).doms { marks }
    stub(registry).roster { roster }
    stub(Dude::Dom::Don).new { don }
    stub(don).name { claimed }
  end

  describe '#call' do
    it 'takes the don that silos.json marks on the dom' do
      marks['zoo'] = { 'don' => 'yak' }
      roster['zoo'] = { 'dom' => 'zoo', 'type' => 'core' }
      expect(sut.call).to eq('yak')
    end

    it 'takes the silo with the dom name when silos.json marks none' do
      roster['zoo'] = { 'dom' => 'zoo', 'type' => 'core' }
      expect(sut.call).to eq('zoo')
    end

    context 'when no silo is marked or named as the dom' do
      let(:claimed) { 'ant' }

      it 'takes the don that the CLAUDE.md of the dom names' do
        expect(sut.call).to eq('ant')
      end
    end

    context 'when neither silos.json nor CLAUDE.md names a don' do
      it 'takes the dom name' do
        expect(sut.call).to eq('zoo')
      end
    end

    context 'when the dom has no label' do
      let(:sut) { described_class.new('zoo', nil, registry) }
      let(:claimed) { 'ant' }

      it 'skips CLAUDE.md and takes the dom name' do
        expect(sut.call).to eq('zoo')
      end
    end
  end
end
