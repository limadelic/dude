require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/home'

describe Dude::Dudes::Home do
  include RR::DSL

  let(:folder) { '/fixture/fig' }
  let(:claude_dir) { "#{folder}/.claude" }
  let(:dudes) { "#{claude_dir}/dudes" }
  let(:path) { "#{dudes}/walter" }
  let(:claude_md) { "#{path}/CLAUDE.md" }
  let(:local_md) { "#{path}/CLAUDE.local.md" }
  let(:tmp) { '/tmp/discard' }

  describe 'defaults' do
    let(:plain) { described_class.new(folder, nil, 'walter') }

    before do
      mock(Dude::Homes).existing(folder, 'walter', files: File) { path }
    end

    it('finds the home on the disk') { expect(plain.path).to eq(path) }
  end

  describe 'discard' do
    let(:sut) { described_class.new(folder, nil, 'walter', **roles) }
    let(:roles) { { files:, tools:, dirs: } }
    let(:files) { Object.new }
    let(:tools) { Object.new }
    let(:dirs) { Object.new }
    let(:home_there) { false }
    let(:md_there) { false }
    let(:local_there) { false }
    let(:claude_there) { false }
    let(:parent_there) { false }
    let(:parent_empty) { true }
    let(:claude_empty) { true }

    before do
      stub(Dude::Homes).existing(folder, 'walter', files:) { path }
      stub(files).exist?(path) { home_there }
      stub(files).exist?(claude_dir) { claude_there }
      stub(files).exist?(claude_md) { md_there }
      stub(files).exist?(local_md) { local_there }
      stub(dirs).exist?(dudes) { parent_there }
      stub(dirs).empty?(dudes) { parent_empty }
      stub(dirs).empty?(claude_dir) { claude_empty }
      stub(tools).mkdir_p(path)
      stub(files).write(claude_md, anything)
      stub(files).write(local_md, anything)
    end

    context 'when the command never made the home' do
      let(:home_there) { true }
      let(:md_there) { true }
      let(:local_there) { true }

      before { dont_allow(files).delete }

      it('does nothing when the command made no home') { sut.discard }
    end

    context 'when the command found the home' do
      let(:home_there) { true }
      let(:md_there) { true }
      let(:local_there) { true }

      before do
        dont_allow(files).write
        sut.make
        dont_allow(tools).mv
        dont_allow(files).delete
      end

      it('keeps both files of another dude') { sut.discard }
    end

    context 'when only the CLAUDE.md of another is there' do
      let(:home_there) { true }
      let(:md_there) { true }

      before do
        sut.make
        dont_allow(tools).mv
        mock(files).delete(local_md)
        dont_allow(files).delete(claude_md)
      end

      it('takes only the new local file') { sut.discard }
    end

    context 'when the write puts the home on disk' do
      before do
        stub(files).write(claude_md, anything) do
          stub(files).exist?(path) { true }
        end
        stub(dirs).mktmpdir { tmp }
        stub(dirs).rmdir(anything)
        sut.make
        mock(tools).mv(path, tmp)
      end

      it('takes the home it made away') { sut.discard }
    end

    context 'when the command made the home' do
      before do
        sut.make
        stub(files).exist?(path) { true }
        stub(tools).mv(anything, anything)
        stub(dirs).mktmpdir { tmp }
        stub(dirs).rmdir(anything)
      end

      context 'with nothing there before' do
        before { mock(tools).mv(path, tmp) }

        it('takes the home to a temp folder') { sut.discard }
      end

      context 'when the dudes folder is empty' do
        before { mock(dirs).rmdir(dudes) }

        it('removes the dudes folder') { sut.discard }
      end

      context 'when the .claude folder is empty' do
        before { mock(dirs).rmdir(claude_dir) }

        it('removes the .claude folder') { sut.discard }
      end

      context 'when the dudes folder was there before' do
        let(:parent_there) { true }

        before { dont_allow(dirs).rmdir(dudes) }

        it('keeps the dudes folder') { sut.discard }
      end

      context 'when the .claude folder was there before' do
        let(:claude_there) { true }

        before { dont_allow(dirs).rmdir(claude_dir) }

        it('keeps the .claude folder') { sut.discard }
      end

      context 'when the dudes folder holds more' do
        let(:parent_empty) { false }

        before { dont_allow(dirs).rmdir(dudes) }

        it('keeps a dudes folder that holds more') { sut.discard }
      end

      context 'when the .claude folder holds more' do
        let(:claude_empty) { false }

        before { dont_allow(dirs).rmdir(claude_dir) }

        it('keeps a .claude folder that holds more') { sut.discard }
      end

      context 'when the home is gone' do
        before do
          stub(files).exist?(path) { false }
          dont_allow(tools).mv
        end

        it('does nothing when the home is gone') { sut.discard }
      end
    end
  end
end
