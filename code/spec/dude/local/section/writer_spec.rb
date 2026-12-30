require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/writer'

module Dude
  module Local
    describe Section::Writer do
      let(:sut) { described_class.new('otter', dudes) }
      let(:dir) { '/fixture/fig/.claude/silos/otter' }
      let(:path) { "#{dir}/CLAUDE.local.md" }
      let(:files) { { path => text } }
      let(:text) { "# otter\n\nSome notes.\n" }
      let(:folder) { Object.new }
      let(:local_block) { Object.new }
      let(:lines) do
        ["## Locals\n", "\n", "- dew: #{dir}/CLAUDE.local.dew.md\n", "\n"]
      end
      let(:section) { "## Locals\n\n- dew: #{dir}/CLAUDE.local.dew.md\n\n" }
      let(:added) { "#{section}#{text}" }
      let(:dudes) { { 'otter' => { 'id' => 'o1', 'type' => 'core' } } }
      let(:written) do
        sut.call
        files[path]
      end

      before do
        stub(folder).path { dir }
        stub(Folder).new('otter') { folder }
        stub(local_block).lines { lines }
        stub(Section::Block).new('otter', dudes, dir) { local_block }
        stub(Files).directory?(dir) { true }
        stub(Files).text { |file| files[file] }
        stub(Files).write { |file, content| files[file] = content }
      end

      it('puts the section first when missing') { expect(written).to eq(added) }

      context 'with a section in the file' do
        let(:text) do
          "# otter\n\n## Locals\n\n- old: x.md\n\n## Notes\n\nKeep.\n"
        end
        let(:edited) { "# otter\n\n#{section}## Notes\n\nKeep.\n" }

        it('replaces the section, keeps the rest') do
          expect(written).to eq(edited)
        end
      end

      context 'with an empty block' do
        let(:lines) { [] }
        let(:text) { "# otter\n\n#{section}## Notes\n\nKeep.\n" }
        let(:removed) { "# otter\n\n## Notes\n\nKeep.\n" }

        it('takes the section out') { expect(written).to eq(removed) }
      end

      context 'with an empty block and no section' do
        let(:lines) { [] }

        before { dont_allow(Files).write }

        it('writes nothing with an empty block and no section') { sut.call }
      end

      context 'with the text already in place' do
        let(:text) { "#{section}# otter\n\nSome notes.\n" }

        before { dont_allow(Files).write }

        it('writes nothing when the text is the same') { sut.call }
      end

      context 'with no folder on disk' do
        before do
          stub(Files).directory?(dir) { false }
          dont_allow(Files).write
        end

        it('writes nothing when the core has no folder') { sut.call }
      end

      context 'with a folder of nil' do
        before do
          stub(folder).path { nil }
          dont_allow(Files).write
        end

        it('writes nothing when the folder of the core is nil') { sut.call }
      end

      context 'with no file on disk' do
        let(:files) { {} }

        it('writes the section to a new file') do
          expect(written).to eq(section)
        end
      end
    end
  end
end
