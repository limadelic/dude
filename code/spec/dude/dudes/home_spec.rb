require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/home'

describe Dude::Dudes::Home do
  include RR::DSL

  let(:sut) { described_class.new(folder, 'fig', 'robin') }
  let(:folder) { '/fixture/fig' }
  let(:path) { "#{folder}/.claude/dudes/robin" }
  let(:tmp) { '/fixture/tmp' }
  let(:files) { {} }
  let(:claude) { "You are robin, a solo of fig.\n" }

  before do
    stub(FileUtils).mkdir_p
    stub(FileUtils).mv
    stub(Dir).mktmpdir { tmp }
    stub(File).write { |file, text| files[file] = text }
  end

  describe 'path' do
    it 'is the dudes folder under the dom folder' do
      expect(sut.path).to eq(path)
    end

    it 'is the silos folder when only the silos home is on disk' do
      stub(File).exist?(anything) { false }
      stub(File).exist?("#{folder}/.claude/silos/robin") { true }
      expect(sut.path).to eq("#{folder}/.claude/silos/robin")
    end

    it 'is the dudes folder when the dudes home is on disk' do
      stub(File).exist?(anything) { false }
      stub(File).exist?("#{folder}/.claude/dudes/robin") { true }
      expect(sut.path).to eq("#{folder}/.claude/dudes/robin")
    end
  end

  describe '.there?' do
    before { mock(File).exist?(path) { true } }

    it('sees the home') { expect(described_class.there?(path)).to be(true) }
  end

  describe 'make' do
    it 'makes the dudes folder with its parents' do
      mock(FileUtils).mkdir_p(path)
      sut.make
    end

    it 'writes the CLAUDE.md of the dude' do
      sut.make
      expect(files["#{path}/CLAUDE.md"]).to eq(claude)
    end

    it 'writes the CLAUDE.local.md of the dude' do
      sut.make
      expect(files["#{path}/CLAUDE.local.md"]).to eq("# robin\n")
    end

    context 'when files are already there' do
      let(:there) { [] }

      before { stub(File).exist?(anything) { |file| there.include?(file) } }

      it 'keeps a CLAUDE.md that is already there' do
        there << "#{path}/CLAUDE.md"
        sut.make
        expect(files).not_to have_key("#{path}/CLAUDE.md")
      end

      it 'keeps a CLAUDE.local.md that is already there' do
        there << "#{path}/CLAUDE.local.md"
        sut.make
        expect(files).not_to have_key("#{path}/CLAUDE.local.md")
      end

      it 'writes only the CLAUDE.local.md when the CLAUDE.md is there' do
        there << "#{path}/CLAUDE.md"
        sut.make
        expect(files.keys).to eq(["#{path}/CLAUDE.local.md"])
      end
    end
  end

  describe 'make with no dom' do
    let(:sut) { described_class.new(folder, nil, 'finch') }
    let(:path) { "#{folder}/.claude/dudes/finch" }

    it 'writes a CLAUDE.md that names the dude with no solo line' do
      sut.make
      expect(files["#{path}/CLAUDE.md"]).to eq("You are finch.\n")
    end
  end

  describe 'discard' do
    before do
      stub(sut).path { path }
      stub(File).exist?(path) { true }
      stub(File).exist?("#{path}/CLAUDE.md") { false }
      stub(File).exist?("#{path}/CLAUDE.local.md") { false }
      stub(Dir).empty? { false }
    end

    it 'moves the dude folder into a new temp folder' do
      stub(File).exist?("#{folder}/.claude") { false }
      stub(File).exist?(path) { false }
      sut.make
      stub(File).exist?(path) { true }
      mock(FileUtils).mv(path, tmp)
      sut.discard
    end

    it 'removes the dudes folder when nothing else is in it' do
      stub(File).exist?("#{folder}/.claude") { true }
      stub(Dir).empty? { true }
      stub(File).exist?(path) { false }
      sut.make
      stub(File).exist?(path) { true }
      mock(Dir).rmdir("#{folder}/.claude/dudes")
      sut.discard
    end

    it 'keeps the dudes folder when other dudes are in it' do
      dont_allow(Dir).rmdir
      sut.discard
    end

    it 'does nothing when the dude folder was never made' do
      stub(File).exist?(path) { false }
      dont_allow(FileUtils).mv
      expect { sut.discard }.not_to raise_error
    end

    it 'moves nothing when the dude folder is gone' do
      stub(File).exist?("#{folder}/.claude") { true }
      stub(File).exist?(path) { false }
      sut.make
      dont_allow(FileUtils).mv
      expect { sut.discard }.not_to raise_error
    end

    it 'deletes the two files it wrote when the folder was there before' do
      stub(File).exist?("#{folder}/.claude") { true }
      mock(File).delete("#{path}/CLAUDE.md")
      mock(File).delete("#{path}/CLAUDE.local.md")
      sut.make
      sut.discard
    end

    context 'with the claude folder' do
      let(:dot) { "#{folder}/.claude" }
      let(:dudes) { "#{folder}/.claude/dudes" }
      let(:existed) { false }
      let(:gone) { [] }

      before do
        stub(File).exist?(dot) { existed }
        stub(Dir).rmdir { |dir| gone << dir }
        stub(File).exist?(path) { false }
        sut.make
        stub(File).exist?(path) { true }
      end

      it 'takes out the claude folder when this run made it and it is empty' do
        stub(Dir).empty? { true }
        sut.discard
        expect(gone).to eq([dudes, dot])
      end

      it 'keeps the claude folder when it has a file of another' do
        stub(Dir).empty? { |dir| dir == dudes }
        sut.discard
        expect(gone).to eq([dudes])
      end

      context 'when the claude folder was there before' do
        let(:existed) { true }

        it 'keeps the empty claude folder' do
          stub(Dir).empty? { true }
          sut.discard
          expect(gone).to eq([dudes])
        end
      end
    end
  end
end
