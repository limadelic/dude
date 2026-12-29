require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/home'

module Dude
  module Dudes
    describe Home do
      let(:folder) { '/fixture/fig' }
      let(:claude_dir) { "#{folder}/.claude" }
      let(:dudes) { "#{claude_dir}/dudes" }
      let(:path) { "#{dudes}/walter" }
      let(:claude_md) { "#{path}/CLAUDE.md" }
      let(:local_md) { "#{path}/CLAUDE.local.md" }
      let(:tmp) { '/tmp/discard' }

      describe 'defaults' do
        let(:plain) { described_class.new(folder, nil, 'walter') }

        before { mock(Homes).existing(folder, 'walter') { path } }

        it('finds the home on the disk') { expect(plain.path).to eq(path) }
      end

      describe 'discard' do
        let(:sut) { described_class.new(folder, nil, 'walter') }
        let(:home_there) { false }
        let(:md_there) { false }
        let(:local_there) { false }
        let(:claude_there) { false }
        let(:parent_there) { false }
        let(:parent_empty) { true }
        let(:claude_empty) { true }

        before do
          stub(Homes).existing(folder, 'walter') { path }
          stub(Files).exist?(path) { home_there }
          stub(Files).exist?(claude_dir) { claude_there }
          stub(Files).exist?(claude_md) { md_there }
          stub(Files).exist?(local_md) { local_there }
          stub(Files).directory?(dudes) { parent_there }
          stub(Files).empty?(dudes) { parent_empty }
          stub(Files).empty?(claude_dir) { claude_empty }
          stub(Files).mkdir_p(path)
          stub(Files).write(claude_md, anything)
          stub(Files).write(local_md, anything)
        end

        context 'when the command never made the home' do
          let(:home_there) { true }
          let(:md_there) { true }
          let(:local_there) { true }

          before { dont_allow(Files).delete }

          it('does nothing when the command made no home') { sut.discard }
        end

        context 'when the command found the home' do
          let(:home_there) { true }
          let(:md_there) { true }
          let(:local_there) { true }

          before do
            dont_allow(Files).write
            sut.make
            dont_allow(Files).mv
            dont_allow(Files).delete
          end

          it('keeps both files of another dude') { sut.discard }
        end

        context 'when only the CLAUDE.md of another is there' do
          let(:home_there) { true }
          let(:md_there) { true }

          before do
            sut.make
            dont_allow(Files).mv
            mock(Files).delete(local_md)
            dont_allow(Files).delete(claude_md)
          end

          it('takes only the new local file') { sut.discard }
        end

        context 'when the write puts the home on disk' do
          before do
            stub(Files).write(claude_md, anything) do
              stub(Files).exist?(path) { true }
            end
            stub(Files).mktmpdir { tmp }
            stub(Files).rmdir(anything)
            sut.make
            mock(Files).mv(path, tmp)
          end

          it('takes the home it made away') { sut.discard }
        end

        context 'when the command made the home' do
          before do
            sut.make
            stub(Files).exist?(path) { true }
            stub(Files).mv(anything, anything)
            stub(Files).mktmpdir { tmp }
            stub(Files).rmdir(anything)
          end

          context 'with nothing there before' do
            before { mock(Files).mv(path, tmp) }

            it('takes the home to a temp folder') { sut.discard }
          end

          context 'when the dudes folder is empty' do
            before { mock(Files).rmdir(dudes) }

            it('removes the dudes folder') { sut.discard }
          end

          context 'when the .claude folder is empty' do
            before { mock(Files).rmdir(claude_dir) }

            it('removes the .claude folder') { sut.discard }
          end

          context 'when the dudes folder was there before' do
            let(:parent_there) { true }

            before { dont_allow(Files).rmdir(dudes) }

            it('keeps the dudes folder') { sut.discard }
          end

          context 'when the .claude folder was there before' do
            let(:claude_there) { true }

            before { dont_allow(Files).rmdir(claude_dir) }

            it('keeps the .claude folder') { sut.discard }
          end

          context 'when the dudes folder holds more' do
            let(:parent_empty) { false }

            before { dont_allow(Files).rmdir(dudes) }

            it('keeps a dudes folder that holds more') { sut.discard }
          end

          context 'when the .claude folder holds more' do
            let(:claude_empty) { false }

            before { dont_allow(Files).rmdir(claude_dir) }

            it('keeps a .claude folder that holds more') { sut.discard }
          end

          context 'when the home is gone' do
            before do
              stub(Files).exist?(path) { false }
              dont_allow(Files).mv
            end

            it('does nothing when the home is gone') { sut.discard }
          end
        end
      end
    end
  end
end
