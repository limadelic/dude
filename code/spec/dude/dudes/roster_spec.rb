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
  let(:saved) { [] }
  let(:followed) { [] }

  before do
    stub(store).read { data }
    stub(store).save { |rows| saved << JSON.generate(rows) }
    stub(cores).follow { |_, *call, &work| follow(call, &work) }
  end

  def follow(call)
    followed << call
    yield
  end

  def text(dudes) = JSON.generate('silos' => dudes, 'doms' => doms)

  describe '#add' do
    let(:otter) { { 'id' => 'ot1' } }
    let(:added) { text('fig' => fig, 'oak' => oak, 'otter' => otter) }

    before { sut.add('silos', 'otter', otter) }

    it('puts the new row last') { expect(saved).to eq([added]) }
    it('follows its core') { expect(followed).to eq([['silos', ['otter']]]) }
  end

  describe '#add of a dom' do
    let(:plum) { { 'label' => '🍑' } }
    let(:added) { data.merge('doms' => doms.merge('plum' => plum)) }

    before { sut.add('doms', 'plum', plum) }

    it('adds it to the doms') { expect(saved).to eq([JSON.generate(added)]) }
  end

  describe '#remove of a dom' do
    let(:robin) { { 'label' => '🐦⑂', 'removed' => true } }
    let(:removed) { data.merge('doms' => { 'robin' => robin }) }

    before { sut.remove('doms', 'robin') }

    it('sets removed on it') { expect(saved).to eq([JSON.generate(removed)]) }
  end

  describe '#remove' do
    let(:gone) { fig.merge('removed' => true) }
    let(:removed) { text('fig' => gone, 'oak' => oak) }

    before { sut.remove('silos', 'fig') }

    it('sets removed on the row') { expect(saved).to eq([removed]) }
    it('follows its core') { expect(followed).to eq([['silos', ['fig']]]) }
  end

  describe '#drop' do
    let(:name) { 'fig' }
    let(:discards) { [] }

    before do
      stub(store).discard { discards << :file }
      sut.drop('silos', name)
    end

    it('takes the row out') { expect(saved).to eq([text('oak' => oak)]) }
    it('keeps the file') { expect(discards).to eq([]) }

    context 'when the row is not there' do
      let(:name) { 'nobody' }

      it('writes nothing') { expect(saved).to eq([]) }
    end

    context 'when it is the last row' do
      let(:data) { { 'silos' => { 'fig' => fig }, 'doms' => {} } }

      it('moves the file away') { expect(discards).to eq([:file]) }
      it('writes no empty file') { expect(saved).to eq([]) }
    end

    context 'when only a dude is left' do
      let(:doms) { {} }

      it('writes the dude') { expect(saved).to eq([text('oak' => oak)]) }
    end

    context 'when only a dom is left' do
      let(:data) { { 'silos' => { 'fig' => fig }, 'doms' => doms } }

      it('writes the dom') { expect(saved).to eq([text({})]) }
    end
  end

  describe '#restore' do
    let(:fig) { { 'id' => 'f1', 'type' => 'solo', 'removed' => true } }
    let(:solo) { { 'id' => 'f1', 'type' => 'solo' } }
    let(:restored) { text('fig' => solo, 'oak' => oak) }

    before { sut.restore('silos', 'fig') }

    it('takes only removed off') { expect(saved).to eq([restored]) }
    it('follows its core') { expect(followed).to eq([['silos', ['fig']]]) }
  end

  describe '#rehome' do
    let(:moved) { fig.merge('home' => '/fig/new') }
    let(:rehomed) { text('fig' => moved, 'oak' => oak) }

    before { sut.rehome('silos', ['fig'], '/fig/new') }

    it('sets the home of the row') { expect(saved).to eq([rehomed]) }
  end

  describe '#move' do
    let(:plum) { fig.merge('dom' => 'plum') }
    let(:moved) { text('fig' => plum, 'oak' => oak) }

    before { sut.move('silos', 'fig', 'plum') }

    it('sets the dom of the row') { expect(saved).to eq([moved]) }
    it('follows no core') { expect(followed).to eq([['silos', []]]) }
  end

  describe '#rename' do
    let(:oak) { { 'id' => 'o1', 'home' => '/old' } }
    let(:bark) { { 'id' => 'o1', 'home' => '/new' } }
    let(:renamed) { text('fig' => fig, 'bark' => bark) }

    before { sut.rename({ 'oak' => 'bark' }, { '/old' => '/new' }) }

    it('saves the new name and home') { expect(saved).to eq([renamed]) }

    it 'follows the cores of the old and the new name' do
      expect(followed).to eq([['silos', %w[oak bark]]])
    end
  end
end
