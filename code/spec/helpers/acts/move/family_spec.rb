require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/family'

describe Dude::Helpers::Acts::Family do
  include RR::DSL

  let(:sut) { described_class.new('fig ⑂ feat', registry, mover) }
  let(:registry) { Object.new }
  let(:mover) { Object.new }
  let(:heron) { Dude::Helpers::Target::MoveTarget.new('heron', 'h1', dom) }
  let(:line) { 'moved heron: dom/fig🔴 → dom/fig🔴⑂feat' }
  let(:doms) do
    {
      'fig' => { 'label' => '~/dom/fig🔴' },
      'fig ⑂ feat' => { 'label' => '~/dom/fig🔴⑂feat' }
    }
  end

  before do
    stub(registry).roster { {} }
    stub(registry).doms { doms }
  end

  describe 'the mover of a dom' do
    let(:sut) { described_class.new('plum', registry) }
    let(:dom) { 'fig' }

    before do
      mock(Dude::Helpers::Acts::Mover).new('plum', registry) { mover }
      mock(mover).check(heron)
    end

    it('checks the dude') { sut.check(heron) }
  end

  describe 'a dude of a dom' do
    let(:dom) { 'fig' }
    let(:printed) { [] }

    before do
      mock(mover).move(heron) { printed << :moved }
      mock(terminal).puts(line) { printed << :printed }
      sut.move(heron)
    end

    it('prints nothing before the move') { expect(printed.first).to be(:moved) }

    it('prints both labels after the move') do
      expect(printed.last).to be(:printed)
    end
  end

  describe 'the answer for a dude that moves' do
    let(:dom) { 'fig' }

    before do
      stub(mover).move
      stub(terminal).puts
    end

    it('is true') { expect(sut.move(heron)).to be(true) }
  end

  describe 'the print of a move' do
    let(:dom) { 'fig' }
    let(:sut) { described_class.new('fig ⑂ feat', registry, mover) }

    before do
      stub(mover).move
      mock(terminal).puts(line)
    end

    it('goes to stdout') { sut.move(heron) }
  end

  describe 'a dude with no dom' do
    let(:dom) { nil }

    before do
      stub(mover).move
      mock(terminal).puts('moved heron: no dom → dom/fig🔴⑂feat')
    end

    it('shows no old label') { sut.move(heron) }
  end

  describe 'a dude that is in the dom already' do
    let(:dom) { 'fig ⑂ feat' }

    before do
      dont_allow(mover).move
      mock(terminal).puts('heron is in fig ⑂ feat already')
    end

    it('says so and moves nothing') { sut.move(heron) }
  end

  describe 'the answer for a dude that is in the dom already' do
    let(:dom) { 'fig ⑂ feat' }

    before { mock(terminal).puts('heron is in fig ⑂ feat already') }

    it('is nil') { expect(sut.move(heron)).to be_nil }
  end

  describe 'the forks of a dude in its dom' do
    let(:dom) { 'fig' }
    let(:names) { sut.forks(heron).map(&:name) }

    before do
      stub(registry).roster do
        {
          'heron' => { 'id' => 'h1', 'dom' => 'fig' },
          'heron ⑂ a' => { 'id' => 'h2', 'parent' => 'heron', 'fork' => 'a' },
          'heron ⑂ b' => {
            'id' => 'h3', 'parent' => 'heron', 'fork' => 'b', 'dom' => 'plum'
          },
          'crow ⑂ c' => {
            'id' => 'h4', 'parent' => 'crow', 'fork' => 'c', 'dom' => 'fig'
          }
        }
      end
    end

    it('lists its forks in the dom') { expect(names).to eq(['heron ⑂ a']) }
  end
end
