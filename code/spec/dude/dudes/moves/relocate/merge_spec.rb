require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/merge'

describe Dude::Dudes::Moves::Relocate::Merge, '#call' do
  include RR::DSL

  let(:files) { Object.new }
  let(:folders) { Object.new }
  let(:moves) { Object.new }
  let(:out) { StringIO.new }
  let(:notice) do
    "both had CLAUDE.local.md: the old one is CLAUDE.local.md.bak\n"
  end
  let(:sut) do
    described_class.new(
      'fig', 'dude/plum', files: files, folders: folders, moves: moves
    )
  end

  before { $stdout = out }
  after { $stdout = STDOUT }

  context 'when both homes have the local' do
    before do
      stub(files).exist?('fig') { true }
      stub(files).exist?('dude/plum') { true }
      stub(files).exist?('dude/plum/CLAUDE.local.md') { true }
      stub(files).directory?('fig/CLAUDE.local.md') { false }
      stub(folders).children('fig') { ['CLAUDE.local.md'] }
      stub(folders).empty?('fig') { true }
      mock(Dude::Dudes::Moves::Bak).aside(
        'dude/plum/CLAUDE.local.md'
      ) { 'dude/plum/CLAUDE.local.md.bak' }.ordered
      mock(moves).mv(
        'fig/CLAUDE.local.md', 'dude/plum/CLAUDE.local.md'
      ).ordered
      mock(folders).rmdir('fig')
    end

    it('keeps the old local as a bak and moves the new one in') { sut.call }
    it('removes the old folder once it is empty') { sut.call }
    it('names the old one') { expect { sut.call }.to output(notice).to_stdout }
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
      stub(folders).children('fig') { ['notes', 'new.md'] }
      stub(folders).children('fig/notes') { [] }
      stub(folders).empty?('fig/notes') { true }
      stub(folders).empty?('fig') { true }
      mock(moves).mv('fig/new.md', 'dude/plum/new.md')
      mock(folders).rmdir('fig/notes')
      mock(folders).rmdir('fig')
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
      stub(folders).children('fig') { ['skills'] }
      stub(folders).empty?('fig') { true }
      mock(Dude::Dudes::Moves::Bak).free(
        'dude/plum/skills'
      ) { 'dude/plum/skills.bak' }
      dont_allow(folders).children('fig/skills')
      dont_allow(folders).rmdir('fig/skills')
      mock(moves).mv('fig/skills', 'dude/plum/skills.bak')
      mock(folders).rmdir('fig')
    end

    it('moves the link aside and leaves its target alone') { sut.call }
  end

  context 'when only the old home is there' do
    before do
      stub(files).exist?('fig') { true }
      stub(files).exist?('dude/plum') { false }
      mock(moves).mkdir_p('dude').ordered
      mock(moves).mv('fig', 'dude/plum').ordered
    end

    it('moves the old home to the new one') { sut.call }
  end

  context 'with the default files and moves' do
    let(:sut) { described_class.new('fig', 'dude/plum') }

    before do
      stub(File).exist?('fig') { true }
      stub(File).exist?('dude/plum') { false }
      mock(FileUtils).mkdir_p('dude')
      mock(FileUtils).mv('fig', 'dude/plum')
      dont_allow(Dir).children
      dont_allow(Dir).rmdir
    end

    it('moves the old home with the default collaborators') { sut.call }
  end

  context 'with the default folders' do
    let(:sut) { described_class.new('fig', 'dude/plum') }

    before do
      stub(File).exist?('fig') { true }
      stub(File).exist?('dude/plum') { true }
      mock(Dir).children('fig') { [] }
      mock(Dir).empty?('fig') { true }
      mock(Dir).rmdir('fig')
      dont_allow(FileUtils).mv
      dont_allow(FileUtils).mkdir_p
    end

    it('removes an empty old home with the default folders') { sut.call }
  end

  context 'when the old home is not there' do
    before do
      stub(files).exist?('fig') { false }
      dont_allow(moves).mkdir_p
      dont_allow(moves).mv
    end

    it('does nothing when the old home is not there') { sut.call }
  end
end
