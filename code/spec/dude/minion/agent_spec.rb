require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  describe Minion::Agent do
    let(:text) { '' }
    let(:asked) { {} }
    let(:input) { { 'subagent_type' => 'walter' }.merge(asked) }
    let(:reason) { described_class.new(input, text).reason }

    it 'asks for haiku' do
      expect(reason).to eq 'send the minion with model haiku'
    end

    context 'when its file is on haiku' do
      let(:text) { "---\nmodel: haiku\n---\n" }

      it('allows no model') { expect(reason).to be_nil }
    end

    context 'when its file cannot be read' do
      let(:text) { nil }

      it('allows no model') { expect(reason).to be_nil }
    end

    context 'when it asks for haiku' do
      let(:asked) { { 'model' => 'haiku' } }

      it('allows no background field') { expect(reason).to be_nil }
    end

    context 'when it asks for sonnet' do
      let(:asked) { { 'model' => 'sonnet' } }

      it('asks for haiku') { expect(reason).to match(/with model haiku/) }
    end

    context 'when it is in the background on haiku' do
      let(:asked) { { 'model' => 'haiku', 'run_in_background' => true } }

      it('is allowed') { expect(reason).to be_nil }
    end

    context 'when it is not in the background' do
      let(:asked) { { 'model' => 'haiku', 'run_in_background' => false } }

      it 'asks for the background' do
        expect(reason).to eq 'send the minion in the background'
      end
    end

    context 'when it is a fork' do
      let(:asked) do
        { 'subagent_type' => 'fork', 'run_in_background' => true }
      end

      it 'asks for a minion' do
        expect(reason).to eq 'send a haiku minion, not a fork'
      end
    end

    context 'when the input is broken' do
      let(:input) { 'text' }

      it('is allowed') { expect(reason).to be_nil }
    end
  end
end
