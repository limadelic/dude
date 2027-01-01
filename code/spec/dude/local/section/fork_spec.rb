require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/fork'

module Dude
  module Local
    describe Section::Fork do
      let(:sut) { described_class.new('otter ⑂ kit') }
      let(:path) { '/fixture/home/CLAUDE.local.kit.md' }
      let(:resolved) { path }
      let(:folder) { true }
      let(:there) { false }
      let(:text) { "# otter ⑂ kit\n" }
      let(:rows) { Object.new }

      before do
        stub(Resolver).path_of(
          'otter ⑂ kit', known: true
        ) { resolved }
        stub(Files).directory?('/fixture/home') { folder }
        stub(Files).exist?(path) { there }
        stub(Dudes::Moves::Trash::Rows).new { rows }
        stub(rows).newest('otter ⑂ kit') { nil }
      end

      describe '#make' do
        context 'when the local is missing' do
          before { mock(Files).write(path, text) }

          it('writes the first line of the local') { sut.make }
        end

        context 'when nothing is written' do
          before { dont_allow(Files).write(path, text) }

          context 'when the local is there' do
            let(:there) { true }

            it 'keeps it' do
              sut.make
            end
          end

          context 'when there is no path' do
            let(:resolved) { nil }

            it 'makes nothing' do
              sut.make
            end
          end

          context 'when there is no folder' do
            let(:folder) { false }

            it 'makes nothing' do
              sut.make
            end
          end
        end

        context 'when the local is there and the trash has its row' do
          let(:there) { true }
          let(:trash) { Object.new }
          let(:local) { Object.new }

          before do
            stub(Dudes::Moves::Trash::Rows).new { trash }
            stub(trash).newest('otter ⑂ kit') { '/trash/otter' }
            stub(Files).exist?('/trash/otter/CLAUDE.local.md') { false }
            stub(Dudes::Moves::Trash::Fork::Local).new('otter ⑂ kit') { local }
            mock(local).take('/trash/otter')
            mock(Files).write(path, text)
          end

          it('takes the old local and writes a new one') { sut.make }
        end

        context 'when the trash has its row and its local' do
          let(:there) { true }
          let(:trash) { Object.new }

          before do
            stub(Dudes::Moves::Trash::Rows).new { trash }
            stub(trash).newest('otter ⑂ kit') { '/trash/otter' }
            stub(Files).exist?('/trash/otter/CLAUDE.local.md') { true }
            dont_allow(Dudes::Moves::Trash::Fork::Local).new
            dont_allow(Files).write(path, text)
          end

          it('keeps the local') { expect(sut.make).to be_nil }
        end

        context 'when the local is there and the trash has no row' do
          let(:there) { true }
          let(:trash) { Object.new }

          before do
            stub(Dudes::Moves::Trash::Rows).new { trash }
            stub(trash).newest('otter ⑂ kit') { nil }
            dont_allow(Dudes::Moves::Trash::Fork::Local).new
            dont_allow(Files).write(path, text)
          end

          it('keeps the local') { sut.make }
        end
      end

      describe '#drop' do
        before do
          stub(Files).write(path, text)
          stub(Files).mktmpdir { '/fixture/tmp' }
        end

        context 'when make wrote the file' do
          before do
            mock(Files).mv(path, '/fixture/tmp')
            sut.make
          end

          it('moves the file that make wrote') { sut.drop }
        end

        context 'when nothing is moved' do
          before { dont_allow(Files).mv(path, '/fixture/tmp') }

          it 'moves nothing if make wrote nothing' do
            sut.drop
          end

          context 'when the local was there' do
            let(:there) { true }

            before { sut.make }

            it 'moves nothing' do
              sut.drop
            end
          end
        end
      end
    end
  end
end
