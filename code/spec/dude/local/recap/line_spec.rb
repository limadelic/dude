require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/line'

describe Dude::Local::Recap::Line do
  include RR::DSL

  let(:block) { Object.new }
  let(:base) { Object.new }
  let(:compact) { Object.new }
  let(:header) { 'Your local: /dew/CLAUDE.local.md.' }
  let(:summary) { 'The local at /dew/CLAUDE.local.md holds all state.' }
  let(:roles) { { base: base, compact: compact } }
  let(:line) { described_class.new(input, block, **roles).call }

  context 'when the event is not PreCompact' do
    before do
      stub(block).header { header }
      dont_allow(compact).call
    end

    %w[startup clear compact].each do |source|
      context "when the source is #{source}" do
        let(:input) { { 'source' => source } }

        before { mock(base).forget }

        it('only forgets the base') { expect(line).to eq(header) }
      end
    end

    context 'when the source is resume' do
      let(:input) { { 'source' => 'resume' } }

      before { dont_allow(base).forget }

      it('only prints the header') { expect(line).to eq(header) }
    end

    context 'when the event is a prompt' do
      let(:input) { { 'hook_event_name' => 'UserPromptSubmit' } }

      before { dont_allow(base).forget }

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
    let(:ids) { { 'session_id' => 'sid', 'transcript_path' => 'x.jsonl' } }

    before do
      stub(Dude::Local::Recap::Base).new('sid') { base }
      stub(Dude::Local::Recap::Compact).new('x.jsonl', block) { compact }
    end

    %w[startup clear].each do |source|
      context "when the source is #{source}" do
        let(:input) { ids.merge('source' => source) }

        before do
          stub(block).header { header }
          mock(base).forget
        end

        it('forgets its own session') { expect(line).to eq(header) }
      end
    end

    context 'when the event is PreCompact' do
      let(:input) { ids.merge('hook_event_name' => 'PreCompact') }

      before { mock(compact).call { summary } }

      it('compacts its own transcript') { expect(line).to eq(summary) }
    end
  end
end
