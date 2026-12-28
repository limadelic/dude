require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/roster'

module Dude
  module Dudes
    class Roster
      describe Roster do
        let(:sut) do
          described_class.new('/fig', store: store, cores: cores, lock: lock)
        end
        let(:store) { Object.new }
        let(:cores) { Object.new }
        let(:lock) { Object.new }
        let(:fig) { { 'id' => 'f1' } }
        let(:oak) { { 'id' => 'o1' } }
        let(:doms) { { 'robin' => { 'label' => '🐦⑂' } } }
        let(:data) do
          { 'dudes' => { 'fig' => fig, 'oak' => oak }, 'doms' => doms }
        end

        before do
          text = JSON.generate(data)
          stub(store).read { JSON.parse(text) }
        end

        def hold_lock = stub(lock).hold { |&work| work.call }

        def stub_write
          stub(cores).follow { |*, &work| work.call }
          hold_lock
        end

        def rows(dudes, doms = self.doms)
          text = JSON.generate('dudes' => dudes, 'doms' => doms)
          satisfy { |saved| JSON.generate(saved) == text }
        end

        describe '#add' do
          let(:otter) { { 'id' => 'ot1' } }
          let(:added) { rows('fig' => fig, 'oak' => oak, 'otter' => otter) }

          before { stub_write }
          after { sut.add('dudes', 'otter', otter) }

          it('puts the new row last') { mock(store).save(added) }
          it('follows its core') do
            mock(cores).follow(data, 'dudes', ['otter'])
          end
        end

        describe '#claim' do
          let(:otter) { { 'id' => 'ot1' } }
          let(:added) { rows('fig' => fig, 'oak' => oak, 'otter' => otter) }

          context 'when the name is free' do
            before { stub_write }
            after { sut.claim('dudes', 'otter', otter) }

            it('saves the new row last') { mock(store).save(added) }
            it('follows its core') do
              mock(cores).follow(data, 'dudes', ['otter'])
            end
          end

          context 'when the name is free and it is claimed' do
            let(:claim) { sut.claim('dudes', 'otter', otter) }

            before do
              stub_write
              stub(store).save
            end

            it('gives true') { expect(claim).to be(true) }
          end

          context 'when the name is taken' do
            let(:claim) { sut.claim('dudes', 'fig', otter) }

            before do
              hold_lock
              dont_allow(cores).follow
              dont_allow(store).save
            end

            it('saves nothing') { claim }
            it('gives false') { expect(claim).to be(false) }
          end
        end

        describe '#add of a dom' do
          let(:plum) { { 'label' => '🍑' } }
          let(:added) { rows(data['dudes'], doms.merge('plum' => plum)) }

          before { stub_write }
          after { sut.add('doms', 'plum', plum) }

          it('adds it to the doms') { mock(store).save(added) }
        end

        describe '#remove of a dom' do
          let(:robin) { { 'label' => '🐦⑂', 'removed' => true } }
          let(:removed) { rows(data['dudes'], 'robin' => robin) }

          before { stub_write }
          after { sut.remove('doms', 'robin') }

          it('sets removed on it') { mock(store).save(removed) }
        end

        describe '#remove' do
          let(:gone) { { 'id' => 'f1', 'removed' => true } }
          let(:removed) { rows('fig' => gone, 'oak' => oak) }

          before { stub_write }
          after { sut.remove('dudes', 'fig') }

          it('sets removed on the row') { mock(store).save(removed) }
          it('follows its core') { mock(cores).follow(data, 'dudes', ['fig']) }
        end

        describe '#remove of a dude with no row' do
          let(:parent) { { 'parent' => 'fig', 'fork' => 'dew' } }
          let(:gone) { { 'id' => 'd1', **parent, 'removed' => true } }
          let(:removed) do
            rows('fig' => fig, 'oak' => oak, 'fig ⑂ dew' => gone)
          end

          before { stub_write }
          after { sut.remove('dudes', 'fig ⑂ dew', 'd1') }

          it('adds a removed row') { mock(store).save(removed) }
        end

        describe '#remove of a fork whose parent has a dom' do
          let(:fig) { { 'id' => 'f1', 'dom' => 'plum' } }
          let(:gone) do
            {
              'id' => 'd1',
              'parent' => 'fig',
              'fork' => 'dew',
              'removed' => true
            }
          end
          let(:removed) do
            rows('fig' => fig, 'oak' => oak, 'fig ⑂ dew' => gone)
          end

          before { stub_write }
          after { sut.remove('dudes', 'fig ⑂ dew', 'd1') }

          it('gives the row no dom of its own') { mock(store).save(removed) }
        end

        describe '#remove of a solo with no row' do
          let(:elm) { { 'id' => 'e1', 'type' => 'solo', 'removed' => true } }
          let(:solo) { rows('fig' => fig, 'oak' => oak, 'elm' => elm) }

          before { stub_write }
          after { sut.remove('dudes', 'elm', 'e1') }

          it('adds a removed solo row') { mock(store).save(solo) }
        end

        describe '#drop' do
          let(:name) { 'fig' }

          after { sut.drop('dudes', name) }

          context 'when the row is there' do
            before { stub_write }

            it('follows its core') do
              mock(cores).follow(data, 'dudes', ['fig'])
            end

            context 'when a row is left' do
              before { dont_allow(store).discard }

              it('takes the row out') { mock(store).save(rows('oak' => oak)) }
            end

            context 'when it is the last row' do
              let(:data) { { 'dudes' => { 'fig' => fig }, 'doms' => {} } }

              before { dont_allow(store).save }

              it('moves the file away') { mock(store).discard }
            end

            context 'when only a dude is left' do
              let(:doms) { {} }

              it('writes the dude') { mock(store).save(rows('oak' => oak)) }
            end

            context 'when only a dom of the same name is left' do
              let(:doms) { { 'fig' => { 'label' => '🌳' } } }
              let(:data) { { 'dudes' => { 'fig' => fig }, 'doms' => doms } }

              it('writes the dom') { mock(store).save(rows({})) }
            end
          end

          context 'when the row is not there' do
            let(:name) { 'nobody' }

            it('takes no lock') { dont_allow(lock).hold }
            it('writes nothing') { dont_allow(store).save }
            it('keeps the file') { dont_allow(store).discard }
          end
        end

        describe '#restore' do
          let(:fig) { { 'id' => 'f1', 'removed' => true } }
          let(:back) { { 'id' => 'f1' } }
          let(:restored) { rows('fig' => back, 'oak' => oak) }

          before { stub_write }
          after { sut.restore('dudes', 'fig') }

          context 'when the row is a fork' do
            let(:fig) do
              {
                'id' => 'f1',
                'parent' => 'oak',
                'fork' => 'fig',
                'removed' => true
              }
            end
            let(:back) { { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' } }

            it('keeps its parent and fork') { mock(store).save(restored) }
          end

          it('takes removed off') { mock(store).save(restored) }
          it('follows its core') { mock(cores).follow(data, 'dudes', ['fig']) }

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
          let(:marked) do
            rows('oak' => oak, 'fig' => { **fig, 'was' => 'elm' })
          end

          before { stub_write }
          after { sut.mark_was('fig', 'elm') }

          it('puts the old name on the row') { mock(store).save(marked) }
          it('follows its core') { mock(cores).follow(data, 'dudes', ['fig']) }
        end

        describe '#unfork' do
          let(:fig) { { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' } }
          let(:solo) { { 'id' => 'f1', 'type' => 'solo', 'home' => '/new' } }
          let(:dudes) { { 'fig' => solo, 'oak' => oak } }

          before { stub_write }
          after { sut.unfork('dudes', 'fig', '/new') }

          it('makes the row a solo') { mock(store).save(rows(dudes)) }

          context 'with the real cores' do
            let(:sut) do
              described_class.new(store: store, cores: real, lock: lock)
            end
            let(:real) { described_class.cores(locals) }
            let(:locals) { Object.new }
            let(:local) { Object.new }

            before do
              mock(store).save(rows(dudes)).ordered
              mock(locals).new('oak', dudes) { local }.ordered
            end

            it('writes the old parent after the save') do
              mock(local).call.ordered
            end
          end
        end

        describe 'the store and the cores that it makes' do
          let(:sut) { described_class.new }
          let(:registry) { Object.new }

          before do
            stub_write
            stub(Transcript).the_registry { registry }
            stub(registry).path { '/fig' }
            stub(Store).new('/fig') { store }
            stub(Cores).new { cores }
            stub(Lock).new('/fig') { lock }
          end

          after { sut.move('dudes', 'fig', 'plum') }

          it('writes to them') { mock(store).save(is_a(Hash)) }
        end

        describe '#rehome' do
          let(:near) { { 'id' => 'f1', 'home' => '/new' } }
          let(:far) { { 'id' => 'o1', 'home' => '/new' } }
          let(:rehomed) { rows('fig' => near, 'oak' => far) }

          before { stub_write }
          after { sut.rehome('dudes', %w[fig oak], '/new') }

          it('sets the home of each row') { mock(store).save(rehomed) }
          it('follows them') { mock(cores).follow(data, 'dudes', %w[fig oak]) }
        end

        describe '#move' do
          let(:plum) { { 'id' => 'f1', 'dom' => 'plum' } }
          let(:moved) { rows('fig' => plum, 'oak' => oak) }

          before { stub_write }
          after { sut.move('dudes', 'fig', 'plum') }

          it('sets the dom of the row') { mock(store).save(moved) }
          it('follows no core') { mock(cores).follow(data, 'dudes', []) }
        end

        describe '#row' do
          it('takes the row') { expect(sut.row('dudes', 'fig')).to eq(fig) }
        end

        describe '#reseat' do
          let(:reseated) { rows('fig' => { 'id' => 'f2' }, 'oak' => oak) }

          before { stub_write }
          after { sut.reseat('dudes', 'fig', 'f2') }

          it('sets the id of the row') { mock(store).save(reseated) }
          it('follows its core') { mock(cores).follow(data, 'dudes', ['fig']) }

          context 'when the row has another key' do
            let(:fig) { { 'id' => 'f1', 'home' => '/old' } }
            let(:moved) { { 'id' => 'f2', 'home' => '/old' } }
            let(:reseated) { rows('fig' => moved, 'oak' => oak) }

            it('keeps the other key of the row') { mock(store).save(reseated) }
          end
        end

        describe '#rename' do
          let(:oak) { { 'id' => 'o1', 'home' => '/old' } }
          let(:bark) { { 'id' => 'o1', 'home' => '/new' } }
          let(:renamed) { rows('fig' => fig, 'bark' => bark) }

          before { stub_write }
          after { sut.rename({ 'oak' => 'bark' }, { '/old' => '/new' }) }

          it('saves the new name and home') { mock(store).save(renamed) }

          it 'follows the cores of the old and the new name' do
            mock(cores).follow(data, 'dudes', %w[oak bark])
          end
        end

        describe 'a write that the cores do not start' do
          before do
            hold_lock
            stub(cores).follow
          end

          after { sut.remove('dudes', 'fig') }

          it('saves nothing') { dont_allow(store).save }
        end
      end
    end
  end
end
