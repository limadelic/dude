require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/dudes/moves/trash/fork/local'

module Dude
  module Dudes
    module Moves
      describe Trash::Fork::Local do
        let(:home) { Object.new }
        let(:sut) { described_class.new('api ⑂ kit', home) }
        let(:kit1) { described_class.new('api ⑂ kit1', home) }
        let(:trashed) { '/trash/api/CLAUDE.local.md' }
        let(:back) { '/fig/api/CLAUDE.local.kit1.md' }

        describe '#take' do
          before do
            stub(home).gone? { false }
            stub(Files).exist?(trashed) { false }
          end

          context 'when the fork has a local' do
            before do
              stub(home).source { '/fig/api' }
              mock(Files).mv('/fig/api/CLAUDE.local.kit.md', trashed)
            end

            it('moves the local to the trash') { sut.take('/trash/api') }
          end

          context 'when the trash has a local' do
            before do
              stub(home).source { '/fig/api' }
              stub(Files).exist?(trashed) { true }
              stub(Files).mktmpdir { '/tmp/x' }
              mock(Files).mv('/fig/api/CLAUDE.local.kit.md', '/tmp/x')
            end

            it('keeps the trashed local aside') { sut.take('/trash/api') }
          end

          context 'when the fork has no local' do
            before do
              stub(home).source { nil }
              dont_allow(Files).mv
            end

            it('does nothing') { sut.take('/trash/api') }
          end

          context 'when the parent is gone and the folder is empty' do
            before do
              stub(home).gone? { true }
              stub(home).source { '/fig/.claude/dudes/api' }
              stub(Files).mv
              stub(Files).empty?('/fig/.claude/dudes/api') { true }
              mock(Files).rmdir('/fig/.claude/dudes/api')
            end

            it('removes the folder') { sut.take('/trash/api') }
          end

          context 'when the parent is gone and the folder is a dom' do
            before do
              stub(home).gone? { true }
              stub(home).source { '/fig' }
              stub(Files).mv
              stub(Files).empty?('/fig') { true }
              dont_allow(Files).rmdir
            end

            it('keeps the dom folder') { sut.take('/trash/api') }
          end

          context 'when the parent is gone and a file is left' do
            before do
              stub(home).gone? { true }
              stub(home).source { '/fig/api' }
              stub(Files).mv
              stub(Files).empty?('/fig/api') { false }
              dont_allow(Files).rmdir
            end

            it('keeps the folder') { sut.take('/trash/api') }
          end
        end

        describe '#give' do
          let(:fig_title) { "# fig ⑂ kit1\n\n- task: one\n" }
          let(:api_title) { "# api ⑂ kit1\n\n- task: one\n" }
          let(:notes_title) { "# fig ⑂ kit1 notes\n" }
          let(:text) { "# api ⑂ kit1\n" }

          before { stub(Files).read(back, encoding: 'UTF-8') { text } }

          context 'when the trash has a local' do
            before do
              stub(home).target { '/fig/api' }
              stub(Files).exist?(trashed) { true }
              stub(Files).exist?(back) { false }
              mock(Files).mkdir_p('/fig/api')
              mock(Files).mv(trashed, back)
            end

            it('gives the local back') { kit1.give('/trash/api') }

            context 'when the title is the one of the parent' do
              before do
                stub(Files).read(back, encoding: 'UTF-8') { fig_title }
                mock(Files).write(back, api_title)
              end

              it('gives the title the name of now') { kit1.give('/trash/api') }
            end

            context 'when a person changed the title' do
              before do
                stub(Files).read(back, encoding: 'UTF-8') { notes_title }
                dont_allow(Files).write
              end

              it('keeps a changed title') { kit1.give('/trash/api') }
            end
          end

          context 'when the name has a file already' do
            before do
              stub(home).target { '/fig/api' }
              stub(Files).exist?(trashed) { true }
              stub(Files).exist?(back) { true }
              stub(Files).mkdir_p('/fig/api')
              stub(Files).mktmpdir { '/tmp/x' }
              mock(Files).mv(back, '/tmp/x')
              mock(Files).mv(trashed, back)
            end

            it('keeps the old file aside') { kit1.give('/trash/api') }
          end
        end
      end
    end
  end
end
