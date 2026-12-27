require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/roster'

describe Dude::Dudes::Roster do
  include RR::DSL

  let(:sut) do
    described_class.new('/fig', store: store, cores: cores, lock: lock)
  end
  let(:store) { Object.new }
  let(:cores) { Object.new }
  let(:lock) { Object.new }
  let(:fig) { { 'id' => 'f1' } }
  let(:oak) { { 'id' => 'o1' } }
  let(:doms) { { 'robin' => { 'label' => '🐦⑂' } } }
  let(:data) { { 'silos' => { 'fig' => fig, 'oak' => oak }, 'doms' => doms } }

  before do
    text = JSON.generate(data)
    stub(store).read { JSON.parse(text) }
    stub(cores).follow { |*, &work| work.call }
    stub(lock).hold { |&work| work.call }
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

  describe '#claim' do
    let(:otter) { { 'id' => 'ot1' } }
    let(:added) { rows('fig' => fig, 'oak' => oak, 'otter' => otter) }

    context 'when the name is free' do
      after { sut.claim('silos', 'otter', otter) }

      it('saves the new row last') { mock(store).save(added) }
      it('follows its core') { mock(cores).follow(data, 'silos', ['otter']) }
    end

    context 'when the name is free and it is claimed' do
      let(:claim) { sut.claim('silos', 'otter', otter) }

      before { stub(store).save }

      it('gives true') { expect(claim).to be(true) }
    end

    context 'when the name is taken' do
      let(:claim) { sut.claim('silos', 'fig', otter) }

      before do
        dont_allow(store).save
        dont_allow(cores).follow
      end

      it('saves nothing') { claim }
      it('gives false') { expect(claim).to be(false) }
    end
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

  describe '#remove of a dude with no row' do
    let(:parent) { { 'parent' => 'fig', 'fork' => 'dew' } }
    let(:gone) { { 'id' => 'd1', **parent, 'removed' => true } }
    let(:removed) { rows('fig' => fig, 'oak' => oak, 'fig ⑂ dew' => gone) }

    after { sut.remove('silos', 'fig ⑂ dew', 'd1') }

    it('adds a removed row') { mock(store).save(removed) }
  end

  describe '#remove of a fork whose parent has a dom' do
    let(:fig) { { 'id' => 'f1', 'dom' => 'plum' } }
    let(:gone) do
      { 'id' => 'd1', 'parent' => 'fig', 'fork' => 'dew', 'removed' => true }
    end
    let(:removed) { rows('fig' => fig, 'oak' => oak, 'fig ⑂ dew' => gone) }

    after { sut.remove('silos', 'fig ⑂ dew', 'd1') }

    it('gives the row no dom of its own') { mock(store).save(removed) }
  end

  describe '#remove of a solo with no row' do
    let(:elm) { { 'id' => 'e1', 'type' => 'solo', 'removed' => true } }
    let(:solo) { rows('fig' => fig, 'oak' => oak, 'elm' => elm) }

    after { sut.remove('silos', 'elm', 'e1') }

    it('adds a removed solo row') { mock(store).save(solo) }
  end

  describe '#drop' do
    let(:name) { 'fig' }

    after { sut.drop('silos', name) }

    it('follows its core') { mock(cores).follow(data, 'silos', ['fig']) }

    context 'when a row is left' do
      before { dont_allow(store).discard }

      it('takes the row out') { mock(store).save(rows('oak' => oak)) }
    end

    context 'when the row is not there' do
      let(:name) { 'nobody' }

      it('takes no lock') { dont_allow(lock).hold }
      it('writes nothing') { dont_allow(store).save }
      it('keeps the file') { dont_allow(store).discard }
    end

    context 'when the row is gone when the lock comes' do
      let(:gone) { JSON.generate('silos' => { 'oak' => oak }, 'doms' => doms) }

      before do
        stub(lock).hold do |&work|
          stub(store).read { JSON.parse(gone) }
          work.call
        end
      end

      it('saves nothing') { dont_allow(store).save }
      it('discards nothing') { dont_allow(store).discard }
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

    context 'when only a dom of the same name is left' do
      let(:doms) { { 'fig' => { 'label' => '🌳' } } }
      let(:data) { { 'silos' => { 'fig' => fig }, 'doms' => doms } }

      it('writes the dom') { mock(store).save(rows({})) }
    end
  end

  describe '#restore' do
    let(:fig) { { 'id' => 'f1', 'removed' => true } }
    let(:back) { { 'id' => 'f1' } }
    let(:restored) { rows('fig' => back, 'oak' => oak) }

    after { sut.restore('silos', 'fig') }

    context 'when the row is a fork' do
      let(:fig) do
        { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig', 'removed' => true }
      end
      let(:back) { { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' } }

      it('keeps its parent and fork') { mock(store).save(restored) }
    end

    it('takes removed off') { mock(store).save(restored) }
    it('follows its core') { mock(cores).follow(data, 'silos', ['fig']) }

    context 'when the row is a solo' do
      let(:fig) { { 'id' => 'f1', 'type' => 'solo', 'removed' => true } }
      let(:back) { { 'id' => 'f1', 'type' => 'solo' } }

      it('keeps its type') { mock(store).save(restored) }
    end

    context 'when the row had another name' do
      let(:fig) { { 'id' => 'f1', 'removed' => true, 'was' => 'elm' } }

      it('takes the old name off') { mock(store).save(restored) }
    end
  end

  describe '#mark_was' do
    let(:marked) { rows('oak' => oak, 'fig' => { **fig, 'was' => 'elm' }) }

    after { sut.mark_was('fig', 'elm') }

    it('puts the old name on the row') { mock(store).save(marked) }
    it('follows its core') { mock(cores).follow(data, 'silos', ['fig']) }
  end

  describe '#unfork' do
    let(:fig) { { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' } }
    let(:solo) { { 'id' => 'f1', 'type' => 'solo', 'home' => '/new' } }
    let(:dudes) { { 'fig' => solo, 'oak' => oak } }

    after { sut.unfork('silos', 'fig', '/new') }

    it('makes the row a solo') { mock(store).save(rows(dudes)) }

    context 'with the real cores' do
      let(:sut) { described_class.new(store: store, cores: real, lock: lock) }
      let(:real) { described_class::Cores.new(locals) }
      let(:locals) { Object.new }
      let(:local) { Object.new }

      before do
        mock(store).save(rows(dudes)).ordered
        mock(locals).new('oak', dudes) { local }.ordered
      end

      it('writes the old parent after the save') { mock(local).call.ordered }
    end
  end

  describe 'the store and the cores that it makes' do
    let(:sut) { described_class.new }

    before do
      stub(Dude::Transcript::DudeRegistry).path { '/fig' }
      stub(described_class::Store).new('/fig') { store }
      stub(described_class::Cores).new { cores }
      stub(described_class::Lock).new('/fig') { lock }
    end

    after { sut.move('silos', 'fig', 'plum') }

    it('writes to them') { mock(store).save(is_a(Hash)) }
  end

  describe 'the lock' do
    let(:events) { [] }
    let(:held) { %i[hold read save release] }
    let(:order) { record { sut.remove('silos', 'fig') } }

    def record(&action)
      action.call
      events
    end

    before do
      stub(lock).hold do |&work|
        events << :hold
        work.call
        events << :release
      end
      stub(store).read do
        events << :read
        data
      end
      stub(store).save { events << :save }
    end

    it('reads and saves inside it') { expect(order).to eq(held) }

    context 'when a name is claimed' do
      let(:held) { %i[hold read read save release] }
      let(:order) { record { sut.claim('silos', 'otter', { 'id' => 'ot1' }) } }

      it('reads and saves inside one hold') { expect(order).to eq(held) }
    end

    context 'when the last row is dropped' do
      let(:data) { { 'silos' => { 'fig' => fig }, 'doms' => {} } }
      let(:held) { %i[read hold read read discard release] }
      let(:order) { record { sut.drop('silos', 'fig') } }

      before { stub(store).discard { events << :discard } }

      it('discards the file inside it') { expect(order).to eq(held) }
    end
  end

  describe '#rehome' do
    let(:near) { { 'id' => 'f1', 'home' => '/new' } }
    let(:far) { { 'id' => 'o1', 'home' => '/new' } }
    let(:rehomed) { rows('fig' => near, 'oak' => far) }

    after { sut.rehome('silos', %w[fig oak], '/new') }

    it('sets the home of each row') { mock(store).save(rehomed) }
    it('follows them') { mock(cores).follow(data, 'silos', %w[fig oak]) }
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
