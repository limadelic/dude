require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/home'

describe Dude::Dudes::Home do
  include RR::DSL

  let(:sut) { described_class.new(folder, 'fig', 'robin', **roles) }
  let(:roles) { { files:, tools:, dirs: } }
  let(:folder) { '/fixture/fig' }
  let(:path) { "#{folder}/.claude/dudes/robin" }
  let(:claude) { "You are robin, a solo of fig.\n" }
  let(:local) { "# robin\n" }
  let(:files) { Object.new }
  let(:tools) { Object.new }
  let(:dirs) { Object.new }

  before do
    stub(files).exist?(anything) { false }
    stub(dirs).exist?(anything) { false }
  end

  describe 'path' do
    it('is the dudes folder') { expect(sut.path).to eq(path) }

    context 'when only the silos home is on disk' do
      let(:silos) { "#{folder}/.claude/silos/robin" }

      before { stub(files).exist?(silos) { true } }

      it('is the silos folder') { expect(sut.path).to eq(silos) }
    end

    context 'when the dudes home is on disk' do
      before { stub(files).exist?(path) { true } }

      it('is the dudes folder') { expect(sut.path).to eq(path) }
    end
  end

  describe '.there?' do
    before { mock(File).exist?(path) { true } }

    it('sees the home') { expect(described_class.there?(path)).to be(true) }
  end

  describe 'make' do
    context 'with the folder' do
      before do
        stub(files).write(anything, anything)
        mock(tools).mkdir_p(path)
      end

      it('makes the dudes folder with its parents') { sut.make }
    end

    context 'with the CLAUDE.md' do
      before do
        stub(tools).mkdir_p
        stub(files).write("#{path}/CLAUDE.local.md", local)
        mock(files).write("#{path}/CLAUDE.md", claude)
      end

      it('writes the CLAUDE.md of the dude') { sut.make }
    end

    context 'with the CLAUDE.local.md' do
      before do
        stub(tools).mkdir_p
        stub(files).write("#{path}/CLAUDE.md", claude)
        mock(files).write("#{path}/CLAUDE.local.md", local)
      end

      it('writes the CLAUDE.local.md of the dude') { sut.make }
    end

    context 'when a CLAUDE.md is already there' do
      before do
        stub(tools).mkdir_p
        stub(files).exist?("#{path}/CLAUDE.md") { true }
        dont_allow(files).write("#{path}/CLAUDE.md", anything)
        mock(files).write("#{path}/CLAUDE.local.md", local)
      end

      it('keeps the CLAUDE.md') { sut.make }
    end

    context 'when a CLAUDE.local.md is already there' do
      before do
        stub(tools).mkdir_p
        stub(files).exist?("#{path}/CLAUDE.local.md") { true }
        dont_allow(files).write("#{path}/CLAUDE.local.md", anything)
        mock(files).write("#{path}/CLAUDE.md", claude)
      end

      it('keeps the CLAUDE.local.md') { sut.make }
    end
  end

  describe 'with the real classes' do
    let(:real) { described_class.new(folder, 'fig', 'robin') }

    before do
      stub(File).exist?(anything) { false }
      stub(File).write(anything, anything)
      stub(Dir).exist?(anything) { false }
      stub(Dir).empty?(anything) { false }
      stub(Dir).mktmpdir { '/fixture/tmp' }
      stub(FileUtils).mkdir_p
    end

    context 'when the command made the home' do
      before do
        mock(File).exist?(path) { false }.ordered
        real.make
        mock(File).exist?(path) { true }.ordered
        mock(FileUtils).mv(path, '/fixture/tmp')
      end

      it('moves the home') { real.discard }
    end
  end

  describe 'make with no dom' do
    let(:sut) { described_class.new(folder, nil, 'finch', **roles) }
    let(:path) { "#{folder}/.claude/dudes/finch" }

    before do
      stub(tools).mkdir_p
      stub(files).write("#{path}/CLAUDE.local.md", "# finch\n")
      mock(files).write("#{path}/CLAUDE.md", "You are finch.\n")
    end

    it('writes a CLAUDE.md that names the dude with no solo line') { sut.make }
  end

  describe 'discard' do
    let(:tmp) { '/fixture/tmp' }
    let(:dot) { "#{folder}/.claude" }
    let(:dudes) { "#{folder}/.claude/dudes" }
    let(:existed) { false }
    let(:parent_there) { false }

    before do
      stub(dirs).mktmpdir { tmp }
      stub(dirs).empty?(anything) { false }
      stub(dirs).exist?(dudes) { parent_there }
      stub(files).exist?(dot) { existed }
      stub(tools).mkdir_p
      stub(files).write(anything, anything)
    end

    context 'when the command never made the home' do
      before { dont_allow(tools).mv(anything, anything) }

      it('does nothing') { sut.discard }
    end

    context 'when the command made the home' do
      before do
        mock(files).exist?(path) { false }.ordered
        sut.make
        mock(files).exist?(path) { true }.ordered
      end

      context 'moves the home into a temp folder' do
        before { mock(tools).mv(path, tmp) }

        it('moves the home') { sut.discard }
      end

      context 'removes the dudes folder when nothing else is in it' do
        before do
          stub(tools).mv
          stub(dirs).empty?(dudes) { true }
          mock(dirs).rmdir(dudes)
        end

        it('removes the dudes folder') { sut.discard }
      end

      context 'keeps the dudes folder when other dudes are in it' do
        before do
          stub(tools).mv
          dont_allow(dirs).rmdir(anything)
        end

        it('keeps the dudes folder') { sut.discard }
      end

      context 'keeps the dudes folder when it was there before the command' do
        let(:parent_there) { true }

        before do
          stub(tools).mv
          stub(dirs).empty?(dudes) { true }
          stub(dirs).empty?(dot) { true }
          mock(dirs).rmdir(dot)
          dont_allow(dirs).rmdir(dudes)
        end

        it('keeps the dudes folder') { sut.discard }
      end

      context 'with the claude folder' do
        before { stub(tools).mv }

        context 'when this run made it and it is empty' do
          before do
            stub(dirs).empty?(dudes) { true }
            stub(dirs).empty?(dot) { true }
            mock(dirs).rmdir(dudes).ordered
            mock(dirs).rmdir(dot).ordered
          end

          it('takes out the claude folder') { sut.discard }
        end

        context 'when it has a file of another' do
          before do
            stub(dirs).empty?(dudes) { true }
            mock(dirs).rmdir(dudes)
            dont_allow(dirs).rmdir(dot)
          end

          it('keeps the claude folder') { sut.discard }
        end

        context 'when the claude folder was there before' do
          let(:existed) { true }

          before do
            stub(dirs).empty?(dudes) { true }
            stub(dirs).empty?(dot) { true }
            mock(dirs).rmdir(dudes)
            dont_allow(dirs).rmdir(dot)
          end

          it('keeps the empty claude folder') { sut.discard }
        end
      end
    end

    context 'when the dude folder is gone after the make' do
      before do
        mock(files).exist?(path) { false }.ordered
        sut.make
        mock(files).exist?(path) { false }.ordered
        dont_allow(tools).mv(anything, anything)
      end

      it('moves nothing') { sut.discard }
    end

    context 'when the home was there before the command' do
      before do
        mock(files).exist?(path) { true }.ordered
        sut.make
        mock(files).exist?(path) { true }.ordered
        mock(files).delete("#{path}/CLAUDE.md")
        mock(files).delete("#{path}/CLAUDE.local.md")
      end

      it('deletes the two files it wrote') { sut.discard }
    end
  end
end
