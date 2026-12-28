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

        before do
          mock(Homes).existing(folder, 'walter') { path }
        end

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
          stub(files).exist?(path) { home_there }
          stub(files).exist?(claude_dir) { claude_there }
          stub(files).exist?(claude_md) { md_there }
          stub(files).exist?(local_md) { local_there }
          stub(files).directory?(dudes) { parent_there }
          stub(files).empty?(dudes) { parent_empty }
          stub(files).empty?(claude_dir) { claude_empty }
          stub(files).mkdir_p(path)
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
            dont_allow(files).mv
            dont_allow(files).delete
          end

          it('keeps both files of another dude') { sut.discard }
        end

        context 'when only the CLAUDE.md of another is there' do
          let(:home_there) { true }
          let(:md_there) { true }

          before do
            sut.make
            dont_allow(files).mv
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
            stub(files).mktmpdir { tmp }
            stub(files).rmdir(anything)
            sut.make
            mock(files).mv(path, tmp)
          end

          it('takes the home it made away') { sut.discard }
        end

        context 'when the command made the home' do
          before do
            sut.make
            stub(files).exist?(path) { true }
            stub(files).mv(anything, anything)
            stub(files).mktmpdir { tmp }
            stub(files).rmdir(anything)
          end

          context 'with nothing there before' do
            before { mock(files).mv(path, tmp) }

            it('takes the home to a temp folder') { sut.discard }
          end

          context 'when the dudes folder is empty' do
            before { mock(files).rmdir(dudes) }

            it('removes the dudes folder') { sut.discard }
          end

          context 'when the .claude folder is empty' do
            before { mock(files).rmdir(claude_dir) }

            it('removes the .claude folder') { sut.discard }
          end

          context 'when the dudes folder was there before' do
            let(:parent_there) { true }

            before { dont_allow(files).rmdir(dudes) }

            it('keeps the dudes folder') { sut.discard }
          end

          context 'when the .claude folder was there before' do
            let(:claude_there) { true }

            before { dont_allow(files).rmdir(claude_dir) }

            it('keeps the .claude folder') { sut.discard }
          end

          context 'when the dudes folder holds more' do
            let(:parent_empty) { false }

            before { dont_allow(files).rmdir(dudes) }

            it('keeps a dudes folder that holds more') { sut.discard }
          end

          context 'when the .claude folder holds more' do
            let(:claude_empty) { false }

            before { dont_allow(files).rmdir(claude_dir) }

            it('keeps a .claude folder that holds more') { sut.discard }
          end

          context 'when the home is gone' do
            before do
              stub(files).exist?(path) { false }
              dont_allow(files).mv
            end

            it('does nothing when the home is gone') { sut.discard }
          end
        end
      end
    end
  end
end
