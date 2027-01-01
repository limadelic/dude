require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/power/restore'

module Dude
  module Interface
    module Commands
      module Power
        describe Restore do
          let(:sut) do
            described_class.new(words, registry, off: off, known: known)
          end
          let(:words) { %w[dom plum] }
          let(:registry) { Object.new }
          let(:off) { Object.new }
          let(:retired) { Object.new }
          let(:writer) { Object.new }
          let(:dom) { Object.new }
          let(:pending) { Object.new }
          let(:relaunch) { Object.new }
          let(:targets) { [['otter', 'o1', '/fixture/plum']] }
          let(:results) { [['otter', :ok, nil]] }
          let(:back) { Object.new }
          let(:known) { Object.new }

          before do
            stub(Dudes::Moves::Trash::Back).new(anything, registry) { back }
            stub(back).call { false }
            stub(Env).session { 'g1' }
            stub(Pending).new(words, retired, 'g1') { pending }
            stub(pending).call { targets }
            stub(Dudes::Roster).new { writer }
            stub(registry).removed { [] }
            stub(registry).removed_rows { {} }
            stub(known).live { [] }
            stub(off).show { false }
          end

          def mock_unmarks
            targets.each do |name, _id, _folder|
              mock(writer).restore('dudes', name).ordered
            end
            mock(Dudes::Sleep::Relaunch).new(targets) { relaunch }.ordered
            stub(relaunch).call { results }
          end

          def quiet
            sut.call
          rescue SystemExit
            nil
          end

          describe '#call' do
            context 'when the name is a live dude' do
              let(:words) { %w[otter -rm] }

              before do
                stub(known).live { ['otter'] }
              end

              before { mock(Terminal).puts('otter is on already') }

              it('says it is on already') { sut.call }
            end

            context 'when the words name a dom' do
              before do
                mock(Dudes::Moves::Aside).takeover(registry, words)
                mock(registry).retired { retired }.ordered
                mock(Dudes::Dom::Retirement)
                  .new('plum', retired) { dom }.ordered
                mock(dom).restore.ordered
                mock_unmarks
              end

              context 'when a dude is back in the dom' do
                before { mock(Terminal).puts('back: otter') }

                it('unmarks the dude and prints its line') { sut.call }
              end

              context 'when a dude of the dom comes back from the trash' do
                let(:trash_dom) { Object.new }

                before do
                  stub(Dudes::Moves::Trash::Dom).new('plum', registry) do
                    trash_dom
                  end
                  stub(trash_dom).call { ['plum.fern'] }
                  mock(writer).restore('dudes', 'plum.fern')
                  mock(Terminal).puts('back: otter')
                end

                it('unmarks the trashed dude too') { sut.call }
              end

              context 'when no dude is retired in the dom' do
                let(:targets) { [] }
                let(:results) { [] }

                before { dont_allow(Terminal).puts }

                it('restores the dom and prints nothing') { sut.call }
              end

              context 'when one dude fails and one is back' do
                let(:gull) { ['gull', 'g1', '/fixture/plum'] }
                let(:targets) { [['otter', 'o1', '/fixture/plum'], gull] }
                let(:results) do
                  [['otter', :failed, 'otter: boom'], ['gull', :ok, nil]]
                end

                before do
                  mock(Terminal).puts('otter: boom').ordered
                  mock(Terminal).puts('back: gull').ordered
                end

                it('prints both lines') { quiet }

                let(:exit_one) { having_attributes(status: 1) }

                it('exits 1') { expect { sut.call }.to raise_error(exit_one) }
              end
            end

            context 'when the word is a dude' do
              let(:words) { %w[otter] }

              before do
                mock(Dudes::Moves::Aside).takeover(registry, words)
                mock(registry).retired { retired }.ordered
                dont_allow(Dudes::Dom::Retirement).new
                mock_unmarks
                mock(Terminal).puts('back: otter')
              end

              it('restores the dude only and prints its line') { sut.call }
            end

            context 'when the on word is in the words' do
              let(:words) { %w[otter on] }

              before do
                stub(back).call { true }
                stub(registry).retired { retired }
                dont_allow(Dudes::Moves::Aside).takeover
                mock(Dudes::Moves::Trash::Back).new('otter', registry) { back }
                mock_unmarks
                mock(Terminal).puts('back: otter')
              end

              it('looks up the dude without the on word') { sut.call }
            end

            context 'when the dude is back from the trash' do
              let(:words) { %w[otter] }

              before do
                stub(back).call { true }
                stub(registry).retired { retired }
                dont_allow(Dudes::Moves::Aside).takeover
                mock_unmarks
                mock(Terminal).puts('back: otter')
              end

              it('restores it and skips the takeover') { sut.call }
            end

            context 'when the name is an off dude' do
              let(:words) { %w[Maple attic] }

              before do
                stub(registry).retired { retired }
                stub(off).show('Maple attic') { true }
                mock(Terminal).puts('back: Maple attic')
              end

              it('prints its back line') { sut.call }
            end

            context 'when the name is struck and also off' do
              let(:words) { %w[dude] }

              before do
                stub(off).show('dude') { true }
                dont_allow(Dudes::Moves::Aside).takeover
                dont_allow(Dudes::Sleep::Relaunch).new
                mock(Terminal).puts('back: dude')
              end

              it('brings the off session back only') { sut.call }
            end
          end
        end
      end
    end
  end
end
