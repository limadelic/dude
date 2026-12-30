require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/line'

module Dude
  module Local
    module Recap
      describe Line do
        let(:block) { Object.new }
        let(:compact) { Object.new }
        let(:header) { 'Your local: /dew/CLAUDE.local.md.' }
        let(:summary) { 'The local at /dew/CLAUDE.local.md holds all state.' }
        let(:roles) { { compact: compact } }
        let(:line) { described_class.new(input, block, **roles).call }

        before { stub(block).header { header } }

        context 'when the event is not PreCompact' do
          before { dont_allow(compact).call }

          context 'when the source starts a new context' do
            let(:input) { { 'source' => 'clear' } }

            before do
              stub(Files).json(anything) { { 'base' => { 'sid' => 1 } } }
              dont_allow(Files).replace(anything, anything)
            end

            it('writes no status.json') { expect(line).to eq(header) }
          end

          context 'when the source is resume' do
            let(:input) { { 'source' => 'resume' } }

            it('only prints the header') { expect(line).to eq(header) }
          end

          context 'when the event is a prompt' do
            let(:input) { { 'hook_event_name' => 'UserPromptSubmit' } }

            it('leaves the local unchanged') { expect(line).to eq(header) }
          end

          context 'when there is no header' do
            let(:input) { {} }
            let(:header) { nil }

            it('prints nothing') { expect(line).to be_nil }
          end
        end

        context 'when the event is PreCompact' do
          let(:input) { { 'hook_event_name' => 'PreCompact' } }

          before { mock(compact).call { summary } }

          it('prints only the summary') { expect(line).to eq(summary) }
        end

        context 'when no role is given' do
          let(:roles) { {} }
          let(:input) do
            { 'hook_event_name' => 'PreCompact', 'transcript_path' => 'x' }
          end

          before do
            stub(Compact).new('x', block) { compact }
            mock(compact).call { summary }
          end

          it('compacts its own transcript') { expect(line).to eq(summary) }
        end
      end
    end
  end
end
