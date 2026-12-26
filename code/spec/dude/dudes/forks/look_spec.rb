require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/forks/look'

describe Dude::Dudes::Forks::Look do
  include RR::DSL

  let(:dude) { Object.new }
  let(:dom) { 'fig' }
  let(:job) { { color: 'blue' } }
  let(:paint) { Object.new }
  let(:sorter) { Object.new }
  let(:calls) { [] }
  let(:sut) { described_class.new(dude) }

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
    before { sut.call('k9') }

    it('paints, then sorts') { expect(calls).to eq(%i[paint sort]) }

    context 'when the parent has no color' do
      let(:job) { {} }

      it { expect(calls).to eq([:sort]) }
    end

    context 'when the parent has no job' do
      let(:job) { nil }

      it { expect(calls).to eq([:sort]) }
    end

    context 'when the parent has no dom' do
      let(:dom) { nil }

      it { expect(calls).to eq([:paint]) }
    end
  end
end
