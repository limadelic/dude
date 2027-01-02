require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/merge'

module Dude
  module Dudes
    module Moves
      module Relocate
        describe Merge, '#call' do
          let(:notice) do
            'both had CLAUDE.local.md: the old one is CLAUDE.local.md.bak'
          end

          let(:sut) { described_class.new('fig', 'dude/plum') }

          context 'when both homes have the local' do
            before do
              stub(Files).exist?('fig') { true }
              stub(Files).exist?('dude/plum') { true }
              stub(Files).exist?('dude/plum/CLAUDE.local.md') { true }
              stub(Files).directory?('fig/CLAUDE.local.md') { false }
              stub(Files).children('fig') { ['CLAUDE.local.md'] }
              stub(Files).empty?('fig') { true }
              mock(Bak).aside(
                'dude/plum/CLAUDE.local.md'
              ) { 'dude/plum/CLAUDE.local.md.bak' }.ordered
              mock(Files).mv(
                'fig/CLAUDE.local.md', 'dude/plum/CLAUDE.local.md'
              ).ordered
              mock(Files).rmdir('fig')
              mock(Terminal).puts(notice)
            end

            it('keeps the old local as a bak and moves the new one in') do
              sut.call
            end
            it('removes the old folder once it is empty') { sut.call }
            it('names the old one') { sut.call }
          end

          context(
            'when both homes have a folder and only the old one has a file'
          ) do
            before do
              stub(Files).exist?('fig') { true }
              stub(Files).exist?('dude/plum') { true }
              stub(Files).exist?('dude/plum/notes') { true }
              stub(Files).exist?('dude/plum/new.md') { false }
              stub(Files).directory?('fig/notes') { true }
              stub(Files).symlink?('fig/notes') { false }
              stub(Files).directory?('dude/plum/notes') { true }
              stub(Files).symlink?('dude/plum/notes') { false }
              stub(Files).children('fig') { ['notes', 'new.md'] }
              stub(Files).children('fig/notes') { [] }
              stub(Files).empty?('fig/notes') { true }
              stub(Files).empty?('fig') { true }
              mock(Files).mv('fig/new.md', 'dude/plum/new.md')
              mock(Files).rmdir('fig/notes')
              mock(Files).rmdir('fig')
            end

            it('merges the folder and moves the name the new home lacks') do
              sut.call
            end
          end

          context 'when the old home has a link to a folder' do
            before do
              stub(Files).exist?('fig') { true }
              stub(Files).exist?('dude/plum') { true }
              stub(Files).exist?('dude/plum/skills') { true }
              stub(Files).directory?('dude/plum/skills') { true }
              stub(Files).directory?('fig/skills') { true }
              stub(Files).symlink?('fig/skills') { true }
              stub(Files).children('fig') { ['skills'] }
              stub(Files).empty?('fig') { true }
              mock(Bak).free(
                'dude/plum/skills'
              ) { 'dude/plum/skills.bak' }
              dont_allow(Files).children('fig/skills')
              dont_allow(Files).rmdir('fig/skills')
              mock(Files).mv('fig/skills', 'dude/plum/skills.bak')
              mock(Files).rmdir('fig')
              mock(Terminal).puts('both had skills: the old one is skills.bak')
            end

            it('moves the link aside and leaves its target alone') { sut.call }
          end

          context 'when only the old home is there' do
            before do
              stub(Files).exist?('fig') { true }
              stub(Files).exist?('dude/plum') { false }
              mock(Files).mkdir_p('dude').ordered
              mock(Files).mv('fig', 'dude/plum').ordered
            end

            it('moves the old home to the new one') { sut.call }
          end

          context 'with the default files and moves' do
            let(:sut) { described_class.new('fig', 'dude/plum') }

            before do
              stub(Files).exist?('fig') { true }
              stub(Files).exist?('dude/plum') { false }
              mock(Files).mkdir_p('dude')
              mock(Files).mv('fig', 'dude/plum')
              dont_allow(Files).children
              dont_allow(Files).rmdir
            end

            it('moves the old home with the default collaborators') { sut.call }
          end

          context 'with the default folders' do
            let(:sut) { described_class.new('fig', 'dude/plum') }

            before do
              stub(Files).exist?('fig') { true }
              stub(Files).exist?('dude/plum') { true }
              mock(Files).children('fig') { [] }
              mock(Files).empty?('fig') { true }
              mock(Files).rmdir('fig')
              dont_allow(Files).mv
              dont_allow(Files).mkdir_p
            end

            it('removes an empty old home with the default folders') do
              sut.call
            end
          end

          context 'when the old home is not empty after the merge' do
            before do
              stub(Files).exist?('fig') { true }
              stub(Files).exist?('dude/plum') { true }
              stub(Files).children('fig') { [] }
              stub(Files).empty?('fig') { false }
              dont_allow(Files).rmdir
            end

            it('keeps the old home') { sut.call }
          end

          context 'when the old home is not there' do
            before do
              stub(Files).exist?('fig') { false }
              dont_allow(Files).mkdir_p
              dont_allow(Files).mv
            end

            it('does nothing when the old home is not there') { sut.call }
          end
        end
      end
    end
  end
end
