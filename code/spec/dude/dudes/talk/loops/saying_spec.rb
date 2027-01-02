require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/saying'

module Dude
  module Dudes
    describe Talk::Loops::Saying do
      let(:human) { { 'kind' => 'human' } }
      let(:peer) { { 'kind' => 'peer' } }
      let(:picture) { { 'type' => 'image', 'source' => 'x' } }
      let(:words) { [picture, { 'type' => 'text', 'text' => 'rake' }] }
      let(:loop_text) { '<command-name>/loop</command-name>' }
      let(:hook) do
        { 'type' => 'attachment', 'attachment' => { 'type' => 'hook' } }
      end

      def say(text, extra = {})
        row = { 'type' => 'user', 'message' => { 'content' => text } }
        described_class.new(row.merge(extra))
      end

      def counts(extra) = say('rake', extra).counted?

      def queue(text, origin = human)
        att = { 'type' => 'queued_command', 'origin' => origin }
        { 'type' => 'attachment', 'attachment' => att.merge('prompt' => text) }
      end

      def sent(text, origin = human) = described_class.new(queue(text, origin))

      context 'with a human row' do
        it { expect(say('rake', 'origin' => human).body).to eq 'rake' }
        it { expect(say('rake', 'origin' => human).human?).to be true }
        it { expect(say('rake', 'origin' => human).peer?).to be false }
        it { expect(say('rake', 'origin' => human).counted?).to be true }
        it { expect(say(words, 'origin' => human).body).to eq 'rake' }
        it { expect(say(words).words).to eq 'rake' }
        it { expect(say([picture]).words).to eq '' }
      end

      context 'with a row that is not counted' do
        it { expect(counts('isMeta' => true)).to be false }
        it { expect(counts('isSidechain' => true)).to be false }
        it { expect(counts('isCompactSummary' => true)).to be false }
        it { expect(counts('promptSource' => 'system')).to be false }
        it { expect(counts('type' => 'assistant')).to be false }
      end

      context 'with a peer row' do
        let(:peered) { { 'origin' => peer, 'isMeta' => true } }

        it { expect(say('from loops', peered).peer?).to be true }
        it { expect(say('from loops', peered).words).to eq 'from loops' }
        it { expect(say('from loops', peered).human?).to be false }
        it { expect(say('from loops', 'origin' => peer).body).to be_nil }
      end

      context 'with a command' do
        it { expect(described_class.command(loop_text)).to eq '/loop' }
        it { expect(described_class.command('rake')).to be_nil }
        it { expect(say(loop_text).body).to eq loop_text }
        it { expect(say(loop_text, 'origin' => peer).body).to be_nil }
      end

      context 'with a queued message' do
        it { expect(sent('rake').attachment?).to be true }
        it { expect(sent('rake').queued.prompt).to eq 'rake' }
        it { expect(sent('rake').queued.human?).to be true }
        it { expect(sent('rake', peer).queued.human?).to be false }
        it { expect(sent('rake', peer).queued.peer?).to be true }
        it { expect(sent(words).queued.prompt).to eq 'rake' }
        it { expect(described_class.new(hook).queued).to be_nil }
        it { expect(described_class.new(hook).attachment?).to be true }
      end
    end
  end
end
