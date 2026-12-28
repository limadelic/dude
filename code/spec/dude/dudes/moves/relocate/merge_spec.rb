require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/merge'

describe Dude::Dudes::Moves::Relocate::Merge, '#call' do
  include RR::DSL

  let(:files) { Object.new }
  let(:notice) do
    'both had CLAUDE.local.md: the old one is CLAUDE.local.md.bak'
  end

  let(:sut) { described_class.new('fig', 'dude/plum', files:) }

  context 'when both homes have the local' do
    before do
      stub(files).exist?('fig') { true }
      stub(files).exist?('dude/plum') { true }
      stub(files).exist?('dude/plum/CLAUDE.local.md') { true }
      stub(files).directory?('fig/CLAUDE.local.md') { false }
      stub(files).children('fig') { ['CLAUDE.local.md'] }
      stub(files).empty?('fig') { true }
      mock(Dude::Dudes::Moves::Bak).aside(
        'dude/plum/CLAUDE.local.md'
      ) { 'dude/plum/CLAUDE.local.md.bak' }.ordered
      mock(files).mv(
        'fig/CLAUDE.local.md', 'dude/plum/CLAUDE.local.md'
      ).ordered
      mock(files).rmdir('fig')
      mock(terminal).puts(notice)
    end

    it('keeps the old local as a bak and moves the new one in') { sut.call }
    it('removes the old folder once it is empty') { sut.call }
    it('names the old one') { sut.call }
  end

  context 'when both homes have a folder and only the old one has a file' do
    before do
      stub(files).exist?('fig') { true }
      stub(files).exist?('dude/plum') { true }
      stub(files).exist?('dude/plum/notes') { true }
      stub(files).exist?('dude/plum/new.md') { false }
      stub(files).directory?('fig/notes') { true }
      stub(files).symlink?('fig/notes') { false }
      stub(files).directory?('dude/plum/notes') { true }
      stub(files).symlink?('dude/plum/notes') { false }
      stub(files).children('fig') { ['notes', 'new.md'] }
      stub(files).children('fig/notes') { [] }
      stub(files).empty?('fig/notes') { true }
      stub(files).empty?('fig') { true }
      mock(files).mv('fig/new.md', 'dude/plum/new.md')
      mock(files).rmdir('fig/notes')
      mock(files).rmdir('fig')
    end

    it('merges the folder and moves the name the new home lacks') { sut.call }
  end

  context 'when the old home has a link to a folder' do
    before do
      stub(files).exist?('fig') { true }
      stub(files).exist?('dude/plum') { true }
      stub(files).exist?('dude/plum/skills') { true }
      stub(files).directory?('dude/plum/skills') { true }
      stub(files).directory?('fig/skills') { true }
      stub(files).symlink?('fig/skills') { true }
      stub(files).children('fig') { ['skills'] }
      stub(files).empty?('fig') { true }
      mock(Dude::Dudes::Moves::Bak).free(
        'dude/plum/skills'
      ) { 'dude/plum/skills.bak' }
      dont_allow(files).children('fig/skills')
      dont_allow(files).rmdir('fig/skills')
      mock(files).mv('fig/skills', 'dude/plum/skills.bak')
      mock(files).rmdir('fig')
      mock(terminal).puts('both had skills: the old one is skills.bak')
    end

    it('moves the link aside and leaves its target alone') { sut.call }
  end

  context 'when only the old home is there' do
    before do
      stub(files).exist?('fig') { true }
      stub(files).exist?('dude/plum') { false }
      mock(files).mkdir_p('dude').ordered
      mock(files).mv('fig', 'dude/plum').ordered
    end

    it('moves the old home to the new one') { sut.call }
  end

  context 'with the default files and moves' do
    let(:sut) { described_class.new('fig', 'dude/plum') }

    before do
      stub(Dude::Files).exist?('fig') { true }
      stub(Dude::Files).exist?('dude/plum') { false }
      mock(Dude::Files).mkdir_p('dude')
      mock(Dude::Files).mv('fig', 'dude/plum')
      dont_allow(Dude::Files).children
      dont_allow(Dude::Files).rmdir
    end

    it('moves the old home with the default collaborators') { sut.call }
  end

  context 'with the default folders' do
    let(:sut) { described_class.new('fig', 'dude/plum') }

    before do
      stub(Dude::Files).exist?('fig') { true }
      stub(Dude::Files).exist?('dude/plum') { true }
      mock(Dude::Files).children('fig') { [] }
      mock(Dude::Files).empty?('fig') { true }
      mock(Dude::Files).rmdir('fig')
      dont_allow(Dude::Files).mv
      dont_allow(Dude::Files).mkdir_p
    end

    it('removes an empty old home with the default folders') { sut.call }
  end

  context 'when the old home is not there' do
    before do
      stub(files).exist?('fig') { false }
      dont_allow(files).mkdir_p
      dont_allow(files).mv
    end

    it('does nothing when the old home is not there') { sut.call }
  end
end
