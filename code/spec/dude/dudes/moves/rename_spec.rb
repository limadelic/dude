require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/moves/rename'
require_relative '../../../../lib/dude/dudes/moves/move_target'

module Dude
  module Dudes
    module Moves
      describe Rename do
        let(:sut) { described_class.new(dudes, new_name, registry, settings:) }
        let(:settings) { Object.new }
        let(:hook) { Object.new }
        let(:dudes) { [MoveTarget.new('otter', 'o1', 'fig')] }
        let(:new_name) { 'wren' }
        let(:registry) { Object.new }
        let(:home) { '/fig/otter' }
        let(:target) { '/fig/wren' }
        let(:rows) do
          {
            'otter' => { 'id' => 'o1', 'home' => home },
            'otter ⑂ dew' => {
              'id' => 'd1', 'parent' => 'otter', 'fork' => 'dew'
            }
          }
        end
        let(:names) { { 'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew' } }
        let(:homes) { { home => target } }
        let(:agents) { { 'otter' => 'wren' } }
        let(:known) { Object.new }
        let(:folder) { Object.new }
        let(:steps) { Object.new }
        let(:wren_taken) { false }
        let(:fork_taken) { false }
        let(:blocked) { false }
        let(:shared) { false }
        let(:taken_name) { 'wren' }
        let(:failure) { "#{taken_name} is there already" }
        let(:moves) do
          [
            [:session, 'o1', 'wren', homes, agents],
            [:session, 'd1', 'wren ⑂ dew', homes, agents],
            [:trash, names, homes, agents],
            [:folder],
            [:park, names, homes, agents]
          ]
        end
        let(:roster) { [:roster, names, homes, {}] }
        let(:act) { sut.method(action) }

        before do
          stub(Rename::Known).new(registry) { known }
          stub(known).rows { rows }
          stub(known).live { [] }
          stub(known).id('otter') { 'o1' }
          stub(known).id('otter ⑂ dew') { 'd1' }
          stub(known).taken?('wren', 'otter') { wren_taken }
          stub(known).taken?('wren ⑂ dew', 'otter ⑂ dew') { fork_taken }
          stub(Rename::Folder).new(home, names, shared) { folder }
          stub(folder).homes { homes }
          stub(folder).agents { agents }
          stub(folder).blocked? { blocked }
          stub(Rename::Steps).new(folder) { steps }
        end

        def status
          act.call
        rescue SystemExit
          nil
        end

        shared_examples 'a refusal' do
          before do
            dont_allow(steps).play
            mock(Terminal).puts(failure)
            mock(Terminal).exit(1) { raise SystemExit }
          end

          it('prints the text and exits 1') { status }
        end

        describe '#check' do
          let(:action) { :check }

          context 'with two dudes' do
            let(:dudes) do
              [
                MoveTarget.new('otter', 'o1', 'fig'),
                MoveTarget.new('dew', 'd1', 'fig')
              ]
            end
            let(:failure) { 'one name for 2 dudes' }

            it_behaves_like 'a refusal'
          end

          context 'with no dude' do
            let(:dudes) { [] }
            let(:failure) { 'one name for 0 dudes' }

            it_behaves_like 'a refusal'
          end

          context 'with a taken name' do
            let(:wren_taken) { true }

            it_behaves_like 'a refusal'
          end

          context 'with a taken name of a fork' do
            let(:fork_taken) { true }
            let(:taken_name) { 'wren ⑂ dew' }

            it_behaves_like 'a refusal'
          end

          context 'with a blocked folder' do
            let(:blocked) { true }

            it_behaves_like 'a refusal'
          end

          context 'when the rename is free' do
            before { dont_allow(steps).play }

            it('passes and writes nothing') do
              expect(sut.check).to be_nil
            end
          end
        end

        describe '#call' do
          let(:action) { :call }

          context 'with a taken name' do
            let(:wren_taken) { true }

            it_behaves_like 'a refusal'
          end

          context 'when the rename is free' do
            before do
              mock(steps).play(moves).ordered
              stub(settings).rename_dudes(names)
              mock(steps).play([roster]).ordered
              mock(Terminal).puts('otter is wren now').ordered
              mock(Terminal).puts('otter ⑂ dew is wren ⑂ dew now').ordered
            end

            it('plays the moves, then prints the lines') { act.call }
          end

          context 'with no settings to move' do
            let(:settings) { nil }

            before do
              mock(steps).play(moves).ordered
              mock(steps).play([roster]).ordered
              mock(Terminal).puts('otter is wren now').ordered
              mock(Terminal).puts('otter ⑂ dew is wren ⑂ dew now').ordered
            end

            it('plays the moves and prints the lines') { act.call }
          end
        end

        describe '#write' do
          context 'without a block' do
            before do
              mock(steps).play(moves).ordered
              mock(settings).rename_dudes(names).ordered
              mock(steps).play([roster]).ordered
              mock(Terminal).puts('otter is wren now').ordered
              mock(Terminal).puts('otter ⑂ dew is wren ⑂ dew now').ordered
            end

            it('plays the moves, the settings, then the roster') { sut.write }
          end

          context 'with a block' do
            before do
              mock(steps).play(moves).ordered
              mock(settings).rename_dudes(names).ordered
              mock(hook).yielded('/fig/wren').ordered
              mock(steps).play([roster]).ordered
              mock(Terminal).puts('otter is wren now').ordered
              mock(Terminal).puts('otter ⑂ dew is wren ⑂ dew now').ordered
            end

            it('yields the new home before the roster') do
              sut.write { |home| hook.yielded(home) }
            end
          end

          context 'with a shared home' do
            let(:rows) do
              super().merge('clone' => { 'id' => 'c9', 'home' => home })
            end
            let(:shared) { true }

            before do
              mock(steps).play(moves).ordered
              mock(settings).rename_dudes(names).ordered
              mock(hook).yielded(nil).ordered
              mock(steps).play([roster]).ordered
              mock(Terminal).puts('otter is wren now').ordered
              mock(Terminal).puts('otter ⑂ dew is wren ⑂ dew now').ordered
            end

            it('yields nil') do
              sut.write { |home| hook.yielded(home) }
            end
          end
        end

        describe '#shared_home?' do
          it('is false with no clone of the home') do
            expect(sut.shared_home?).to be false
          end

          context 'with a clone of the home' do
            let(:rows) do
              super().merge('clone' => { 'id' => 'c9', 'home' => home })
            end
            let(:shared) { true }

            it('is true') { expect(sut.shared_home?).to be true }

            it('builds the folder with the shared home') do
              expect(sut.check).to be_nil
            end
          end
        end
      end
    end
  end
end
