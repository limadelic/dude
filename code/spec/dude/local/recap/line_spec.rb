require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/line'

describe Dude::Local::Recap::Line do
  include RR::DSL

  let(:block) { Object.new }
  let(:base) { Object.new }
  let(:compact) { Object.new }
  let(:forgotten) { [] }
  let(:header) { 'Your local: /dew/CLAUDE.local.md.' }
  let(:summary) { 'The local at /dew/CLAUDE.local.md holds all state.' }
  let(:line) do
    described_class.new(input, block, base: base, compact: compact).call
  end

  before do
    stub(block).header { header }
    stub(base).forget { forgotten << :base }
  end

  %w[startup clear compact].each do |source|
    context "when the source is #{source}" do
      let(:input) { { 'source' => source } }

      it('prints only the header') { expect(line).to eq(header) }

      it 'forgets the base of the session' do
        expect { line }.to change { forgotten }.to([:base])
      end
    end
  end

  context 'when the source is resume' do
    let(:input) { { 'source' => 'resume' } }

    it('prints only the header') { expect(line).to eq(header) }
    it('keeps the base') { expect { line }.not_to(change { forgotten }) }
  end

  context 'when the event is a prompt' do
    let(:input) { { 'hook_event_name' => 'UserPromptSubmit' } }

    it('prints only the header') { expect(line).to eq(header) }
    it('keeps the base') { expect { line }.not_to(change { forgotten }) }
  end

  context 'when there is no header' do
    let(:input) { {} }
    let(:header) { nil }

    it('prints nothing') { expect(line).to be_nil }
  end

  context 'when the event is PreCompact' do
    let(:input) { { 'hook_event_name' => 'PreCompact' } }

    before { stub(compact).call { summary } }

    it('prints only the summary') { expect(line).to eq(summary) }
  end
end
