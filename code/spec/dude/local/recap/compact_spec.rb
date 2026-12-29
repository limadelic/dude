require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/compact'

module Dude
  module Local
    module Recap
      describe Compact do
        let(:path) { '/dew/CLAUDE.local.md' }
        let(:block) { Object.new }
        let(:merges) { Object.new }
        let(:merge) { Object.new }
        let(:lock) { Object.new }
        let(:writers) { Object.new }
        let(:writer) { Object.new }
        let(:rileys) { Object.new }
        let(:riley) { Object.new }
        let(:row) { nil }
        let(:roles) { { merge: merges, writer: writers, riley: rileys } }
        let(:short) do
          "The local at #{path} holds all state. Keep only this path."
        end
        let(:long) do
          "The local at #{path} holds all state. " \
      "Keep only the riley below and this path.\n- riley: blorp"
        end
        let(:summary) { described_class.new('x.jsonl', block, **roles).call }

        before { stub(block).path { path } }

        context 'when there is a local' do
          let(:wrote) { true }

          before do
            stub(merges).new('x.jsonl') { merge }
            stub(rileys).new(path) { riley }
            stub(riley).line { row }
            mock(merge).locked(path) { |&work| [work.call, lock.free] }.ordered
            mock(writers).new(merge, block) { writer }.ordered
            mock(writer).call { wrote }.ordered
          end

          context 'when the writer writes' do
            before do
              mock(merge).mark.ordered
              mock(lock).free.ordered
            end

            it('does all in the lock') { expect(summary).to eq(short) }

            context 'when the local has a riley line' do
              let(:row) { '- riley: blorp' }

              it('gives it word for word') { expect(summary).to eq(long) }
            end
          end

          context 'when the writer writes nothing' do
            let(:wrote) { false }

            before do
              dont_allow(merge).mark
              mock(lock).free.ordered
            end

            it('marks nothing') { expect(summary).to eq(short) }
          end
        end

        context 'when there is no local' do
          let(:path) { nil }

          before { dont_allow(merges).new }

          it('gives nothing') { expect(summary).to be_nil }
        end
      end
    end
  end
end
