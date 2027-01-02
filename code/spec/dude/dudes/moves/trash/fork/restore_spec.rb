require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/dudes/moves/trash/fork/restore'

module Dude
  module Local
    describe Dudes::Moves::Trash::Fork::Restore do
      let(:sut) { described_class.new('silo', home, path) }
      let(:home) { '/p/silo' }
      let(:path) { "#{home}/CLAUDE.local.zim.md" }
      let(:folder) { '/trash/silo' }
      let(:rows) { Object.new }
      let(:stay) { Object.new }

      before do
        stub(Dudes::Moves::Trash::Rows).new { rows }
        stub(rows).newest('silo') { folder }
        stub(Files).exist?(home) { false }
        stub(Files).exist?(path) { false }
      end

      describe '#call' do
        context 'when the home is gone' do
          before do
            mock(Dudes::Moves::Trash::Stay).new('silo', home, folder) { stay }
            mock(stay).call
          end

          it('brings the home back from the trash') { sut.call }
        end

        context 'when the home has only a local of another fork' do
          before do
            stub(Files).exist?(home) { true }
            stub(Files).entries(home) { ['CLAUDE.local.sub.md'] }
            mock(Dudes::Moves::Trash::Stay).new('silo', home, folder) { stay }
            mock(stay).call
          end

          it('brings the home back from the trash') { sut.call }
        end

        context 'when the home has a file of its own' do
          before do
            stub(Files).exist?(home) { true }
            stub(Files).entries(home) { ['CLAUDE.md'] }
            dont_allow(Dudes::Moves::Trash::Stay).new
          end

          it('asks nothing of the trash') { sut.call }
        end

        context 'when the path has a file' do
          before do
            stub(Files).exist?(path) { true }
            dont_allow(Dudes::Moves::Trash::Stay).new
          end

          it('asks nothing of the trash') { sut.call }
        end
      end
    end
  end
end
