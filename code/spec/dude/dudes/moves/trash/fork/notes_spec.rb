require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/dudes/moves/trash/fork/notes'

include Errno

module Dude
  module Dudes
    module Moves
      describe Trash::Fork::Notes do
        let(:sut) { described_class.new('otter', home, roster) }
        let(:roster) { Object.new }
        let(:home) { '/fig/.claude/dudes/otter' }
        let(:source) { "#{home}/CLAUDE.md" }
        let(:forks) { [{ 'id' => 'k1' }] }
        let(:folder) { '/forks/k1' }

        before do
          stub(Env).forks { '/forks' }
          stub(roster).forks('otter') { forks }
          stub(Files).exist?(source) { true }
          stub(Files).exist?("#{folder}/CLAUDE.md") { false }
        end

        describe '#call' do
          context 'when a fork stays' do
            before do
              mock(Files).mkdir_p(folder)
              mock(Files).cp(source, "#{folder}/CLAUDE.md")
            end

            it('copies the CLAUDE.md of the home to its folder') { sut.call }
          end

          context 'when the home is not given' do
            let(:home) { nil }

            before { dont_allow(Files).cp }

            it('copies nothing') { sut.call }
          end

          context 'when the home has no CLAUDE.md' do
            before do
              stub(Files).exist?(source) { false }
              dont_allow(Files).cp
            end

            it('copies nothing') { sut.call }
          end

          context 'when no fork stays' do
            let(:forks) { [] }

            before { dont_allow(Files).cp }

            it('copies nothing') { sut.call }
          end

          context 'when the fork already has a copy' do
            before do
              stub(Files).exist?("#{folder}/CLAUDE.md") { true }
              dont_allow(Files).cp
            end

            it('keeps the copy') { sut.call }
          end
        end

        describe '#back' do
          context 'when the copy has the text of the home' do
            before do
              stub(Files).exist?("#{folder}/CLAUDE.md") { true }
              stub(Files).read(source) { 'rules' }
              stub(Files).read("#{folder}/CLAUDE.md") { 'rules' }
              stub(Files).exist?(folder) { true }
              stub(Files).mktmpdir { '/tmp/t' }
              mock(Files).mv(folder, '/tmp/t')
            end

            it('moves the folder of the fork to scratch') { sut.back }
          end

          context 'when the copy has the text of another home' do
            before do
              stub(Files).exist?("#{folder}/CLAUDE.md") { true }
              stub(Files).read(source) { 'rules' }
              stub(Files).read("#{folder}/CLAUDE.md") { 'old rules' }
              dont_allow(Files).mv
            end

            it('moves nothing') { sut.back }
          end

          context 'when a fork has no copy' do
            before do
              stub(Files).exist?("#{folder}/CLAUDE.md") { false }
              dont_allow(Files).mv
            end

            it('moves nothing') { sut.back }
          end

          context 'when the home is not given' do
            let(:home) { nil }

            before do
              stub(Files).exist?("#{folder}/CLAUDE.md") { true }
              stub(Files).read(source) { 'rules' }
              stub(Files).read("#{folder}/CLAUDE.md") { 'rules' }
              dont_allow(Files).mv
            end

            it('moves nothing') { sut.back }
          end
        end

        describe '#move without a folder' do
          before do
            stub(Files).exist?(folder) { false }
            dont_allow(Files).mv
          end

          it('moves nothing') { sut.move('k1') }
        end

        describe '#move' do
          before do
            stub(Files).exist?(folder) { true }
            stub(Files).mktmpdir { '/tmp/t' }
            mock(Files).mv(folder, '/tmp/t')
          end

          it('moves the folder of the fork to scratch') { sut.move('k1') }
        end

        describe '#rename' do
          before { stub(Files).exist?(folder) { true } }

          context 'when the folder is there' do
            before { mock(Files).mv(folder, '/forks/k2') }

            it('moves the folder of the old id to the new id') do
              sut.rename('k1', 'k2')
            end
          end

          context 'when the other hook moved the folder already' do
            before do
              stub(Files).mv(folder, '/forks/k2') { raise ENOENT }
            end

            it('moves nothing and does not raise') { sut.rename('k1', 'k2') }
          end

          context 'when the folder is not there' do
            before do
              stub(Files).exist?(folder) { false }
              dont_allow(Files).mv
            end

            it('moves nothing') { sut.rename('k1', 'k2') }
          end
        end
      end
    end
  end
end
