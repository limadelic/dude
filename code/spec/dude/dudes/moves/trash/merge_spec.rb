require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/trash/merge'

module Dude
  module Dudes
    module Moves
      describe Trash::Merge do
        let(:sut) { described_class.new(home, folder) }
        let(:home) { '/p/.claude/dudes/otter' }
        let(:folder) { '/tmp/d/rm/o1' }
        let(:local) { 'CLAUDE.local.kit.md' }
        let(:to) { File.join(folder, 'home', local) }

        before do
          stub(Files).exist?(home) { true }
          stub(Files).entries(home) { [local] }
          stub(Files).exist?(to) { false }
          stub(Files).mktmpdir { '/tmp/t' }
        end

        describe '#call' do
          context 'when the home is not there' do
            before do
              stub(Files).exist?(home) { false }
              dont_allow(Files).mv(anything, anything)
            end

            it('does nothing') { sut.call }
          end

          context 'when the home has a local' do
            before do
              mock(Files).mv(File.join(home, local), to)
              mock(Files).mv(home, '/tmp/t')
            end

            it('moves the local and the empty home aside') { sut.call }
          end

          context 'when the folder has a file of that name' do
            before do
              stub(Files).exist?(to) { true }
              mock(Bak).aside(to)
              mock(Files).mv(File.join(home, local), to)
              mock(Files).mv(home, '/tmp/t')
            end

            it('puts the old file aside first') { sut.call }
          end

          context 'when the home has no local of the fork' do
            let(:notes) { File.join(folder, 'home', 'notes.md') }

            before do
              stub(Files).entries(home) { ['notes.md'] }
              stub(Files).exist?(to) { true }
              stub(Files).exist?(notes) { false }
              dont_allow(Files).mv(to, anything)
              mock(Files).mv(File.join(home, 'notes.md'), notes)
              mock(Files).mv(home, '/tmp/t')
            end

            it('keeps the trash local where it is') { sut.call }
          end
        end
      end
    end
  end
end
