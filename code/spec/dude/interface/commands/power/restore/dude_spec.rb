require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/interface/commands/power/restore'
require_relative '../../../../../examples/restore_stubs'

module Dude
  module Interface
    module Commands
      module Power
        describe Restore do
          include_context 'restore with stubs'

          describe '#call' do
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
