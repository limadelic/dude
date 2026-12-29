require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

module Dude
  describe Minion::Owner do
    let(:definitions) { Object.new }
    let(:text) { "- @code: write code\n- @gito: git and PRs\n" }
    let(:prompt) { "owner: code\nwrite it" }
    let(:name) { 'code' }
    let(:input) { { 'subagent_type' => 'steward', 'prompt' => prompt } }
    let(:reason) { described_class.new(input, name, definitions).reason }

    before { stub(definitions).text('steward') { text } }

    context 'with no owner lines' do
      let(:text) { "---\nmodel: haiku\n---\n" }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with no owner first line' do
      let(:prompt) { 'write it' }

      it('asks for owner') { expect(reason).to match(/with owner: NAME/) }
    end

    context 'when the caller is the owner' do
      it('is silent') { expect(reason).to be_nil }

      context 'with an @ on the owner line' do
        let(:prompt) { "owner: @code\nwrite it" }

        it('is silent') { expect(reason).to be_nil }
      end

      context 'with spaces on the owner line' do
        let(:prompt) { "owner:  code  \nwrite it" }

        it('is silent') { expect(reason).to be_nil }
      end

      context 'with a fork of it' do
        let(:name) { 'code ⑂ rando' }
        let(:prompt) { "owner: code ⑂ rando\nwrite it" }

        it('is silent') { expect(reason).to be_nil }
      end
    end

    context 'when another owns it' do
      let(:prompt) { "owner: gito\nwrite it" }

      it('sends it there') { expect(reason).to include '@gito, send it' }
    end
  end
end
