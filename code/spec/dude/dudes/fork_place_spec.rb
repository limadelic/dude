require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/fork_place'

describe Dude::Dudes::ForkPlace do
  include RR::DSL

  let(:dude) { Object.new }
  let(:dom) { 'fig' }
  let(:job) { { color: 'blue' } }
  let(:paint) { Object.new }
  let(:sorter) { Object.new }
  let(:calls) { [] }
  let(:sut) { described_class.new('k9', dude) }

  before do
    stub(dude).id { 'o1' }
    stub(dude).dom { dom }
    stub(Dude::Dudes::Paint).job_of('o1') { job }
    stub(Dude::Dudes::Paint).new('k9', 'blue') { paint }
    stub(paint).call { calls << :paint }
    stub(Dude::Dom::Sort).new('fig') { sorter }
    stub(sorter).call { calls << :sort }
  end

  describe '#call' do
    it 'paints the fork in the color of the parent' do
      sut.call
      expect(calls).to include(:paint)
    end

    it 'sorts the dom of the parent' do
      sut.call
      expect(calls).to include(:sort)
    end

    it 'paints before it sorts' do
      sut.call
      expect(calls).to eq([:paint, :sort])
    end

    context 'when the parent has no color' do
      let(:job) { {} }

      it 'does not paint the fork' do
        dont_allow(Dude::Dudes::Paint).new('k9', nil)
        sut.call
        expect(calls).to eq([:sort])
      end
    end

    context 'when the parent has no job' do
      let(:job) { nil }

      it 'does not paint the fork' do
        dont_allow(Dude::Dudes::Paint).new('k9', nil)
        sut.call
        expect(calls).to eq([:sort])
      end
    end

    context 'when the parent has no dom' do
      let(:dom) { nil }

      it 'does not sort the fork' do
        dont_allow(Dude::Dom::Sort).new(nil)
        sut.call
        expect(calls).to eq([:paint])
      end
    end
  end
end
