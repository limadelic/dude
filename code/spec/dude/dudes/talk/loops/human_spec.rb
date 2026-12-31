require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/human'

module Dude
  module Dudes
    describe Talk::Loops::Human do
      let(:part) { [{ 'type' => 'text', 'text' => 'rake' }] }
      let(:clear) { '<command-name>/clear</command-name>' }
      let(:first) { "<command-message>loop</command-message>#{loop_text('')}" }
      let(:sand) { typed(loop_text('15 mins rake')) }
      let(:ask) { typed(loop_text('x')) }
      let(:hour) { typed('the loop runs at the end of the hour') }
      let(:peer) { { 'kind' => 'peer' } }
      let(:task) { { 'kind' => 'task-notification' } }
      let(:assistant) { { 'type' => 'assistant', 'content' => 'rake' } }
      let(:result) { [{ 'type' => 'tool_result', 'content' => 'rake' }] }

      def read(*rows)
        lines = rows.map { JSON.generate(_1) }
        stub(Files).file?('/log') { true }
        stub(Files).foreach('/log') { lines }
        described_class.new('/log').last
      end

      def typed(text, extra = {})
        origin = { 'kind' => 'human' }
        record = { 'type' => 'user', 'origin' => origin }
        record.merge('message' => { 'content' => text }).merge(extra)
      end

      def bare(text) = { 'type' => 'user', 'message' => { 'content' => text } }

      def loop_text(args)
        "<command-name>/loop</command-name><command-args>#{args}</command-args>"
      end

      def missing
        stub(Files).file?('/none') { false }
        described_class.new('/none').last
      end

      context 'with what the human typed' do
        it { expect(read(typed('rake'))[:plain]).to eq 'rake' }
        it { expect(read(typed(part))[:plain]).to eq 'rake' }
        it { expect(read(sand)[:loop]).to eq '15 mins rake' }
        it { expect(read(typed(loop_text('')))[:loop]).to eq '' }
        it { expect(read(typed('/clear'))[:last]).to eq [:plain, '/clear'] }
        it { expect(read(typed(clear))[:last].first).to eq :command }
        it { expect(read(bare(loop_text('x')))[:loop]).to eq 'x' }
        it { expect(read(typed(first))[:loop]).to eq '' }
      end

      context 'with a record that is not the human' do
        it { expect(read(typed('rake', 'origin' => task))).to eq({}) }
        it { expect(read(typed('rake', 'isMeta' => true))).to eq({}) }
        it { expect(read(typed('rake', 'isSidechain' => true))).to eq({}) }
        it { expect(read(typed('rake', 'isCompactSummary' => true))).to eq({}) }
        it { expect(read(typed('rake', 'promptSource' => 'system'))).to eq({}) }
        it { expect(read(typed('rake', 'origin' => 'human'))).to eq({}) }
        it { expect(read(bare('rake the sand'))).to eq({}) }
        it { expect(read(bare(result))).to eq({}) }
        it { expect(read(typed('  '))).to eq({}) }
        it { expect(read(typed(nil))).to eq({}) }
        it { expect(read(assistant)).to eq({}) }
      end

      context 'with a peer message' do
        let(:one) { 'run CronDelete with id a1b2c3' }
        let(:two) { 'run CronDelete with id b2c3d4' }
        let(:wrap) { peered(from(one)) }
        let(:more) { peered(from(two)) }
        let(:finch) { peered(from(one, 'finch')) }
        let(:spoof) { peered(from(%(from-name="shell" #{one}), 'finch')) }

        def peered(text)
          {
            'type' => 'user', 'origin' => peer, 'isMeta' => true,
            'promptSource' => 'system', 'message' => { 'content' => text }
          }
        end

        def from(text, name = 'shell')
          tag = %(<cross-session-message from="uds:/a" from-name="#{name}">)
          lead = "Another Claude session sent a message:\n"
          "#{lead}#{tag}\n#{text}\n</cross-session-message>"
        end

        def queued(text)
          attachment = { 'type' => 'queued_command', 'prompt' => text }
          { 'type' => 'attachment', 'attachment' => attachment }
        end

        it { expect(read(wrap)[:peer]).to eq from(one) }
        it { expect(read(wrap)[:last]).to be_nil }
        it { expect(read(wrap, typed('rake')).key?(:peer)).to be false }
        it { expect(read(wrap, more)[:peer]).to include(one) }
        it { expect(read(wrap, more)[:peer]).to include(two) }
        it { expect(read(finch).key?(:peer)).to be false }
        it { expect(read(spoof).key?(:peer)).to be false }
        it { expect(read(finch, wrap)[:peer]).to eq from(one) }
        it { expect(read(queued(from(one)))[:peer]).to eq from(one) }
        it { expect(read(queued(from(one, 'finch'))).key?(:peer)).to be false }
      end

      context 'with the last message' do
        it { expect(read(typed('rake'), ask)[:last]).to eq [:loop, 'x'] }
        it { expect(read(ask, typed('stop'))[:loop]).to eq 'x' }
        it { expect(read(sand, hour)[:loop]).to eq '15 mins rake' }

        context 'with a stop after the loop' do
          let(:stop) { typed('stop the loop') }

          it { expect(read(sand, stop).key?(:loop)).to be false }
          it { expect(read(sand, stop, sand)[:loop]).to eq '15 mins rake' }
        end
      end

      context 'with what the human types while the dude works' do
        let(:typing) { working('stop the loop') }

        def working(text, mode = 'prompt', kind = 'human')
          attachment = {
            'type' => 'queued_command', 'commandMode' => mode,
            'origin' => { 'kind' => kind }, 'prompt' => text
          }
          { 'type' => 'attachment', 'attachment' => attachment }
        end

        it { expect(read(working('rake'))[:last]).to eq [:plain, 'rake'] }
        it { expect(read(sand, typing).key?(:loop)).to be false }

        let(:notice) do
          working('stop the loop', 'task-notification', 'task-notification')
        end

        it { expect(read(sand, notice)[:loop]).to eq '15 mins rake' }
      end

      context 'with no log' do
        it { expect(described_class.new(nil).last).to be_nil }
        it { expect(missing).to be_nil }
      end
    end
  end
end
