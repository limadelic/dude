require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/trash/fork_local'

module Dude
  module Dudes
    module Moves
      describe Trash::ForkLocal do
        let(:sut) { described_class.new('/fig/api') }
        let(:local) { '/fig/api/CLAUDE.local.kit.md' }
        let(:trashed) { '/trash/api/CLAUDE.local.md' }
        let(:back) { '/fig/api/CLAUDE.local.kit1.md' }

        describe '#take' do
          context 'when the fork has a local' do
            before do
              stub(Files).exist?(local) { true }
              mock(Files).mv(local, trashed)
            end

            it('moves the local to the trash') { sut.take('kit', '/trash/api') }
          end

          context 'when the fork has no local' do
            before do
              stub(Files).exist?(local) { false }
              dont_allow(Files).mv
            end

            it('does nothing') { sut.take('kit', '/trash/api') }
          end
        end

        describe '#give' do
          context 'when the trash has a local' do
            before do
              stub(Files).exist?(trashed) { true }
              stub(Files).exist?(back) { false }
              mock(Files).mkdir_p('/fig/api')
              mock(Files).mv(trashed, back)
            end

            it('gives the local back') { sut.give('kit1', '/trash/api') }
          end

          context 'when the name has a file already' do
            before do
              stub(Files).exist?(trashed) { true }
              stub(Files).exist?(back) { true }
              stub(Files).mkdir_p('/fig/api')
              stub(Files).mktmpdir { '/tmp/x' }
              mock(Files).mv(back, '/tmp/x')
              mock(Files).mv(trashed, back)
            end

            it('keeps the old file aside') { sut.give('kit1', '/trash/api') }
          end
        end
      end
    end
  end
end
