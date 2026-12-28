require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/home'

module Dude
  module Dudes
    describe Home do
      let(:sut) { described_class.new(folder, 'fig', 'robin') }
      let(:folder) { '/fixture/fig' }
      let(:claude_dir) { "#{folder}/.claude" }
      let(:dudes) { "#{claude_dir}/dudes" }
      let(:silos) { "#{claude_dir}/silos/robin" }
      let(:path) { "#{dudes}/robin" }
      let(:claude_md) { "#{path}/CLAUDE.md" }
      let(:local_md) { "#{path}/CLAUDE.local.md" }
      let(:claude) { "You are robin, a solo of fig.\n" }
      let(:local) { "# robin\n" }
      let(:silos_there) { false }
      let(:home_there) { false }
      let(:claude_there) { false }
      let(:md_there) { false }
      let(:local_there) { false }
      let(:parent_there) { false }

      before do
        stub(files).exist?(silos) { silos_there }
        stub(files).exist?(path) { home_there }
        stub(files).exist?(claude_dir) { claude_there }
        stub(files).exist?(claude_md) { md_there }
        stub(files).exist?(local_md) { local_there }
        stub(files).directory?(dudes) { parent_there }
      end

      describe 'path' do
        it('is the dudes folder') { expect(sut.path).to eq(path) }

        context 'when only the silos home is on disk' do
          let(:silos_there) { true }

          it('is the silos folder') { expect(sut.path).to eq(silos) }
        end

        context 'when the dudes home is on disk' do
          let(:home_there) { true }

          it('is the dudes folder when on disk') do
            expect(sut.path).to eq(path)
          end
        end
      end

      describe '.there?' do
        before { mock(Files).exist?(path) { true } }

        it('sees the home') { expect(described_class.there?(path)).to be(true) }
      end

      describe 'make' do
        context 'with the folder' do
          before do
            stub(files).write(claude_md, claude)
            stub(files).write(local_md, local)
            mock(files).mkdir_p(path)
          end

          it('makes the dudes folder with its parents') { sut.make }
        end

        context 'with the CLAUDE.md' do
          before do
            stub(files).mkdir_p(path)
            stub(files).write(local_md, local)
            mock(files).write(claude_md, claude)
          end

          it('writes the CLAUDE.md of the dude') { sut.make }
        end

        context 'with the CLAUDE.local.md' do
          before do
            stub(files).mkdir_p(path)
            stub(files).write(claude_md, claude)
            mock(files).write(local_md, local)
          end

          it('writes the CLAUDE.local.md of the dude') { sut.make }
        end

        context 'when a CLAUDE.md is already there' do
          let(:md_there) { true }

          before do
            stub(files).mkdir_p(path)
            dont_allow(files).write(claude_md, claude)
            mock(files).write(local_md, local)
          end

          it('keeps the CLAUDE.md') { sut.make }
        end

        context 'when a CLAUDE.local.md is already there' do
          let(:local_there) { true }

          before do
            stub(files).mkdir_p(path)
            dont_allow(files).write(local_md, local)
            mock(files).write(claude_md, claude)
          end

          it('keeps the CLAUDE.local.md') { sut.make }
        end
      end

      describe 'with the real classes' do
        let(:real) { described_class.new(folder, 'fig', 'robin') }

        before do
          stub(Files).exist?(silos) { false }
          stub(Files).exist?(claude_dir) { false }
          stub(Files).exist?(claude_md) { false }
          stub(Files).exist?(local_md) { false }
          stub(Files).write(claude_md, claude)
          stub(Files).write(local_md, local)
          stub(Files).directory?(dudes) { false }
          stub(Files).empty?(dudes) { false }
          stub(Files).empty?(claude_dir) { false }
          stub(Files).mktmpdir { '/fixture/tmp' }
          stub(Files).mkdir_p(path)
        end

        context 'when the command made the home' do
          before do
            mock(Files).exist?(path) { false }.ordered
            real.make
            mock(Files).exist?(path) { true }.ordered
            mock(Files).mv(path, '/fixture/tmp')
          end

          it('moves the home with the real classes') { real.discard }
        end
      end

      describe 'make with no dom' do
        let(:sut) { described_class.new(folder, nil, 'finch') }
        let(:path) { "#{dudes}/finch" }
        let(:silos) { "#{claude_dir}/silos/finch" }

        before do
          stub(files).mkdir_p(path)
          stub(files).write(local_md, "# finch\n")
          mock(files).write(claude_md, "You are finch.\n")
        end

        it('writes a CLAUDE.md that names the dude with no solo line') do
          sut.make
        end
      end

      describe 'discard' do
        let(:tmp) { '/fixture/tmp' }
        let(:dudes_empty) { false }
        let(:claude_empty) { false }

        before do
          stub(files).mktmpdir { tmp }
          stub(files).empty?(dudes) { dudes_empty }
          stub(files).empty?(claude_dir) { claude_empty }
          stub(files).mkdir_p(path)
          stub(files).write(claude_md, claude)
          stub(files).write(local_md, local)
        end

        context 'when the command never made the home' do
          before { dont_allow(files).mv }

          it('does nothing') { sut.discard }
        end

        context 'when the command made the home' do
          before do
            mock(files).exist?(path) { false }.ordered
            sut.make
            mock(files).exist?(path) { true }.ordered
          end

          context 'moves the home into a temp folder' do
            before { mock(files).mv(path, tmp) }

            it('moves the home') { sut.discard }
          end

          context 'removes the dudes folder when nothing else is in it' do
            let(:dudes_empty) { true }

            before do
              stub(files).mv(path, tmp)
              mock(files).rmdir(dudes)
            end

            it('removes the dudes folder') { sut.discard }
          end

          context 'keeps the dudes folder when other dudes are in it' do
            before do
              stub(files).mv(path, tmp)
              dont_allow(files).rmdir
            end

            it('keeps the dudes folder with other dudes') { sut.discard }
          end

          context(
            'keeps the dudes folder when it was there before the command'
          ) do
            let(:parent_there) { true }
            let(:dudes_empty) { true }
            let(:claude_empty) { true }

            before do
              stub(files).mv(path, tmp)
              mock(files).rmdir(claude_dir)
              dont_allow(files).rmdir(dudes)
            end

            it('keeps the dudes folder that was there before') { sut.discard }
          end

          context 'with the claude folder' do
            before { stub(files).mv(path, tmp) }

            context 'when this run made it and it is empty' do
              let(:dudes_empty) { true }
              let(:claude_empty) { true }

              before do
                mock(files).rmdir(dudes).ordered
                mock(files).rmdir(claude_dir).ordered
              end

              it('takes out the claude folder') { sut.discard }
            end

            context 'when it has a file of another' do
              let(:dudes_empty) { true }

              before do
                mock(files).rmdir(dudes)
                dont_allow(files).rmdir(claude_dir)
              end

              it('keeps the claude folder') { sut.discard }
            end

            context 'when the claude folder was there before' do
              let(:claude_there) { true }
              let(:dudes_empty) { true }
              let(:claude_empty) { true }

              before do
                mock(files).rmdir(dudes)
                dont_allow(files).rmdir(claude_dir)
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
            dont_allow(files).mv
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
  end
end
