require_relative '../../../spec_helper'
require 'dude/interface/bar/state'

module Dude
  module Interface
    describe Bar::State do
      let(:path) { '/h/dude/bar.json' }
      let(:dir) { '/h/dude' }
      let(:store) { Object.new }
      let(:sut) { described_class.new(path, store:) }
      let(:data) { {} }
      let(:file_exists) { false }
      let(:defaults) { %w[context pomo sun moon models account] }
      let(:no_stored) do
        {
          'context' => true, 'pomo' => false, 'sun' => true,
          'moon' => true, 'models' => true, 'account' => false
        }
      end

      before do
        stub(store).read { data }
        stub(store).hold { |&block| block.call }
        stub(Files).exist?(path) { file_exists }
      end

      def stand_folder = stub(Files).mkdir_p(dir)

      describe '#names' do
        it('has the six pieces in order') { expect(sut.names).to eq(defaults) }

        context 'with a stored order' do
          let(:data) { { 'order' => %w[models nope models 3 usage] } }
          let(:want) { %w[models sun moon context pomo account] }

          it('has the stored order first') { expect(sut.names).to eq(want) }
        end
      end

      describe '#states' do
        it('has pomo and account off') { expect(sut.states).to eq(no_stored) }

        context 'with pieces stored' do
          let(:data) { { 'pieces' => { 'models' => false, 'pomo' => true } } }
          let(:want) { no_stored.merge('models' => false, 'pomo' => true) }

          it('is off for the false pieces') { expect(sut.states).to eq(want) }
        end

        context 'with usage stored off' do
          let(:data) { { 'pieces' => { 'usage' => false } } }
          let(:want) { no_stored.merge('sun' => false, 'moon' => false) }

          it('is off for sun and moon') { expect(sut.states).to eq(want) }
        end

        context 'with a file that is not JSON' do
          let(:data) { nil }

          it('is the defaults') { expect(sut.states).to eq(no_stored) }
        end
      end

      describe '#enabled' do
        context 'with pieces stored' do
          let(:pieces) do
            { 'context' => false, 'pomo' => true, 'models' => false }
          end
          let(:data) { { 'pieces' => pieces } }

          let(:want) { %w[pomo sun moon] }

          it('lists the pieces that are on') { expect(sut.enabled).to eq(want) }
        end

        context 'with a stored order' do
          let(:data) { { 'order' => %w[models usage] } }
          let(:want) { %w[models sun moon context] }

          it('lists the stored order') { expect(sut.enabled).to eq(want) }
        end

        context 'with a file that is not JSON' do
          let(:data) { nil }
          let(:want) { %w[context sun moon models] }

          it('lists the defaults that are on') do
            expect(sut.enabled).to eq(want)
          end
        end
      end

      describe '#valid?' do
        it('is true with a file that holds {}') do
          expect(sut.valid?).to be(true)
        end

        context 'with a file that is not JSON' do
          let(:data) { nil }

          it('is false') { expect(sut.valid?).to be(false) }
        end
      end

      describe '#set' do
        context 'with a piece that is off' do
          let(:want) { { 'pieces' => { 'models' => false } } }

          before do
            stand_folder
            mock(store).write(want)
          end

          it('writes the piece') { sut.set('models', false) }
        end

        context 'with no folder' do
          before do
            mock(Files).mkdir_p(dir)
            stub(store).write({ 'pieces' => { 'models' => false } })
          end

          it('makes the folder') { sut.set('models', false) }
        end

        context 'with a piece that is on already' do
          before { dont_allow(store).write }

          it('writes nothing') { sut.set('context', true) }
        end

        context 'with a piece that is off by default' do
          let(:want) { { 'pieces' => { 'pomo' => true } } }

          before do
            stand_folder
            mock(store).write(want)
          end

          it('writes it as on') { sut.set('pomo', true) }
        end

        context 'with other pieces and a key it does not know' do
          let(:data) {
            { 'pieces' => { 'sort' => ['a'], 'pomo' => false }, 'other' => 1 }
          }
          let(:want) {
            {
              'pieces' => {
                'sort' => ['a'], 'pomo' => false, 'models' => false
              },
              'other' => 1
            }
          }

          before do
            stand_folder
            mock(store).write(want)
          end

          it('keeps them and adds the piece') { sut.set('models', false) }
        end

        context 'with pomo on, which is off by default' do
          let(:data) { { 'pieces' => { 'pomo' => true } } }
          let(:file_exists) { true }

          before { mock(Files).delete(path) }

          it('removes the file') { sut.set('pomo', false) }
        end

        context 'with the last piece off' do
          let(:data) { { 'pieces' => { 'models' => false } } }
          let(:file_exists) { true }

          before { mock(Files).delete(path) }

          it('removes the file') { sut.set('models', true) }
        end

        context 'with the last piece off and another key' do
          let(:data) { { 'pieces' => { 'models' => false }, 'other' => 1 } }
          let(:want) { { 'other' => 1 } }

          before do
            stand_folder
            mock(store).write(want)
          end

          it('keeps the other key') { sut.set('models', true) }
        end
      end

      describe '#sort' do
        context 'with names' do
          let(:want) { { 'order' => %w[models sun moon context pomo account] } }

          before do
            stand_folder
            mock(store).write(want)
          end

          it('puts the named pieces first') { sut.sort(%w[models sun moon]) }
        end

        context 'with a name given twice' do
          let(:want) { { 'order' => %w[models context pomo sun moon account] } }

          before do
            stand_folder
            mock(store).write(want)
          end

          it('counts it once') { sut.sort(%w[models models]) }
        end

        context 'with no names and a stored order' do
          let(:data) { { 'order' => %w[models usage] } }
          let(:file_exists) { true }

          before { mock(Files).delete(path) }

          it('removes the file') { sut.sort([]) }
        end

        context 'with the default order' do
          before { dont_allow(store).write }

          it('writes no file') { sut.sort(defaults) }
        end

        context 'with pieces and a stored order' do
          let(:data) do
            { 'pieces' => { 'models' => false }, 'order' => %w[usage] }
          end
          let(:want) { { 'pieces' => { 'models' => false } } }

          before do
            stand_folder
            mock(store).write(want)
          end

          it('keeps the pieces') { sut.sort([]) }
        end
      end

      describe 'the hold' do
        context 'when the hold does not yield' do
          before do
            stub(store).hold
            dont_allow(store).read
            dont_allow(store).write
          end

          it('reads and writes in the hold') { sut.set('models', false) }
          it('sorts in the hold') { sut.sort(%w[models]) }
        end
      end

      describe '#forget' do
        context 'with a file' do
          let(:file_exists) { true }

          before { mock(Files).delete(path) }

          it('removes the file') { sut.forget }
        end

        context 'with no file' do
          before { dont_allow(Files).delete(path) }

          it('removes nothing') { sut.forget }
        end

        context 'with a file in the hold' do
          let(:file_exists) { true }

          before do
            mock(store).hold
            dont_allow(Files).delete
          end

          it('forgets in the hold') { sut.forget }
        end
      end

      describe 'the last piece off' do
        let(:data) { { 'pieces' => { 'models' => false } } }
        let(:file_exists) { true }

        before do
          mock(store).hold { |&block| block.call }
          mock(Files).delete(path)
        end

        it('drops an empty one with no second hold') { sut.set('models', true) }
      end

      describe '.no_piece' do
        let(:refusal) { described_class.no_piece('star') }
        let(:want) do
          'no piece named star, pick from: brain, pomo, sun, moon, ' \
          'models, account'
        end

        it('names the word and the pick list') { expect(refusal).to eq(want) }
      end

      describe 'the defaults' do
        context 'with the default files' do
          let(:sut) { described_class.new(path, store:) }

          before do
            mock(Files).exist?(path) { true }
            mock(Files).delete(path)
          end

          it('removes the file with files') { sut.forget }
        end

        context 'with the default tools' do
          let(:sut) { described_class.new(path, store:) }

          before do
            mock(Files).mkdir_p(dir)
            stub(store).write({ 'pieces' => { 'models' => false } })
          end

          it('makes the folder with files') { sut.set('models', false) }
        end

        context 'with the default store' do
          let(:sut) { described_class.new }
          let(:data) { { 'pieces' => { 'models' => false } } }

          before do
            stub(Env).home { '/h' }
            mock(Claude::Settings::SettingsFile)
              .new('/h/.claude/dude/bar.json') do
              store
            end
          end

          it('reads bar.json') { expect(sut.states['models']).to be(false) }
        end
      end
    end
  end
end
