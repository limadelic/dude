require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/roster'

describe Dude::Dudes::Roster do
  include RR::DSL

  let(:sut) { described_class.new('/fig', store: store, cores: cores) }
  let(:store) { Object.new }
  let(:cores) { Object.new }
  let(:fig) { { 'id' => 'f1' } }
  let(:oak) { { 'id' => 'o1' } }
  let(:doms) { { 'robin' => { 'label' => '🐦⑂' } } }
  let(:data) { { 'silos' => { 'fig' => fig, 'oak' => oak }, 'doms' => doms } }

  before do
    text = JSON.generate(data)
    stub(store).read { JSON.parse(text) }
    stub(cores).follow { |*, &work| work.call }
  end

  def rows(dudes, doms = self.doms)
    text = JSON.generate('silos' => dudes, 'doms' => doms)
    satisfy { |saved| JSON.generate(saved) == text }
  end

  describe '#add' do
    let(:otter) { { 'id' => 'ot1' } }
    let(:added) { rows('fig' => fig, 'oak' => oak, 'otter' => otter) }

    after { sut.add('silos', 'otter', otter) }

    it('puts the new row last') { mock(store).save(added) }
    it('follows its core') { mock(cores).follow(data, 'silos', ['otter']) }
  end

  describe '#add of a dom' do
    let(:plum) { { 'label' => '🍑' } }
    let(:added) { rows(data['silos'], doms.merge('plum' => plum)) }

    after { sut.add('doms', 'plum', plum) }

    it('adds it to the doms') { mock(store).save(added) }
  end

  describe '#remove of a dom' do
    let(:robin) { { 'label' => '🐦⑂', 'removed' => true } }
    let(:removed) { rows(data['silos'], 'robin' => robin) }

    after { sut.remove('doms', 'robin') }

    it('sets removed on it') { mock(store).save(removed) }
  end

  describe '#remove' do
    let(:gone) { { 'id' => 'f1', 'removed' => true } }
    let(:removed) { rows('fig' => gone, 'oak' => oak) }

    after { sut.remove('silos', 'fig') }

    it('sets removed on the row') { mock(store).save(removed) }
    it('follows its core') { mock(cores).follow(data, 'silos', ['fig']) }
  end

  describe '#drop' do
    let(:name) { 'fig' }

    after { sut.drop('silos', name) }

    context 'when a row is left' do
      before { dont_allow(store).discard }

      it('takes the row out') { mock(store).save(rows('oak' => oak)) }
    end

    context 'when the row is not there' do
      let(:name) { 'nobody' }

      it('writes nothing') { dont_allow(store).save }
      it('keeps the file') { dont_allow(store).discard }
    end

    context 'when it is the last row' do
      let(:data) { { 'silos' => { 'fig' => fig }, 'doms' => {} } }

      before { dont_allow(store).save }

      it('moves the file away') { mock(store).discard }
    end

    context 'when only a dude is left' do
      let(:doms) { {} }

      it('writes the dude') { mock(store).save(rows('oak' => oak)) }
    end

    context 'when only a dom is left' do
      let(:data) { { 'silos' => { 'fig' => fig }, 'doms' => doms } }

      it('writes the dom') { mock(store).save(rows({})) }
    end
  end

  describe '#restore' do
    let(:fig) { { 'id' => 'f1', 'removed' => true } }
    let(:back) { { 'id' => 'f1' } }
    let(:restored) { rows('fig' => back, 'oak' => oak) }

    after { sut.restore('silos', 'fig') }

    it('takes removed off') { mock(store).save(restored) }
    it('follows its core') { mock(cores).follow(data, 'silos', ['fig']) }

    context 'when the row is a solo' do
      let(:fig) { { 'id' => 'f1', 'type' => 'solo', 'removed' => true } }
      let(:back) { { 'id' => 'f1', 'type' => 'solo' } }

      it('keeps its type') { mock(store).save(restored) }
    end
  end

  describe '#rehome' do
    let(:moved) { { 'id' => 'f1', 'home' => '/fig/new' } }
    let(:rehomed) { rows('fig' => moved, 'oak' => oak) }

    after { sut.rehome('silos', ['fig'], '/fig/new') }

    it('sets the home of the row') { mock(store).save(rehomed) }
  end

  describe '#move' do
    let(:plum) { { 'id' => 'f1', 'dom' => 'plum' } }
    let(:moved) { rows('fig' => plum, 'oak' => oak) }

    after { sut.move('silos', 'fig', 'plum') }

    it('sets the dom of the row') { mock(store).save(moved) }
    it('follows no core') { mock(cores).follow(data, 'silos', []) }
  end

  describe '#rename' do
    let(:oak) { { 'id' => 'o1', 'home' => '/old' } }
    let(:bark) { { 'id' => 'o1', 'home' => '/new' } }
    let(:renamed) { rows('fig' => fig, 'bark' => bark) }

    after { sut.rename({ 'oak' => 'bark' }, { '/old' => '/new' }) }

    it('saves the new name and home') { mock(store).save(renamed) }

    it 'follows the cores of the old and the new name' do
      mock(cores).follow(data, 'silos', %w[oak bark])
    end
  end

  describe 'a write that the cores do not start' do
    before { stub(cores).follow }

    after { sut.remove('silos', 'fig') }

    it('saves nothing') { dont_allow(store).save }
  end
end
