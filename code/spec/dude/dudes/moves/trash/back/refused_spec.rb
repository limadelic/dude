require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/dudes/moves/trash/back'
require_relative '../../../../../../lib/dude/dudes/moves/trash/fork/notes'
require_relative '../../../../../../lib/dude/claude/transcript/record'
require_relative '../../../../../examples/back_stubs'

module Dude
  module Dudes
    module Moves
      describe Trash::Back do
        include_context 'with a dude in the trash'

        describe '#refused?' do
          context 'when the trashed session has no transcript' do
            let(:exists) { false }

            it('is refused') { expect(sut.refused?).to be true }
          end

          context 'when the trashed session has a transcript' do
            it('is not refused') { expect(sut.refused?).to be false }
          end

          context 'when no trash row has the name' do
            before { stub(rows).newest('otter') { nil } }

            it('is not refused') { expect(sut.refused?).to be false }
          end
        end

        describe '#call' do
          let(:got) { sut.call }

          context 'when no trash row has the name' do
            before do
              stub(rows).newest('otter') { nil }
              dont_allow(roster).add
            end

            it('gives nothing back') { expect(sut.call).to be false }
          end

          context 'when the session has no transcript' do
            let(:exists) { false }

            before do
              dont_allow(roster).add
              dont_allow(parked).put
              dont_allow(Files).mv('/tmp/d/rm/o1', '/tmp/t')
            end

            it('refuses before it gives or moves') { expect(got).to be false }
          end

          context 'when the row has no session id' do
            let(:roster_row) { { 'home' => home } }

            before do
              dont_allow(roster).add
              dont_allow(Files).mv('/tmp/d/rm/o1', '/tmp/t')
            end

            it('refuses before it gives or moves') { expect(got).to be false }
          end
        end
      end
    end
  end
end
