require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/minion'

module Dude
  describe Minion::Bash::Again do
    let(:same) { described_class::SAME }
    let(:asked) { '{"message":{"content":"cut the docs"}}' }
    let(:stop) { 'time is up: stop now' }
    let(:refusal) { { type: 'tool_result', content: stop, is_error: true } }
    let(:jobs) { [[asked, row(refusal)]] }
    let(:reason) { described_class.new(jobs).reason }

    def row(*blocks) = JSON.generate(message: { content: blocks })

    it('refuses a job that was stopped') { expect(reason).to eq same }

    context 'with no job' do
      let(:jobs) { [] }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with a job that ended well' do
      let(:refusal) { { type: 'tool_result', content: stop } }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with a line that is no JSON' do
      let(:jobs) { [['time is up']] }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with a line that is not UTF-8' do
      let(:jobs) { [["\xFF\xFE"]] }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with a block that is no hash' do
      let(:jobs) { [[asked, row(nil)]] }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with a hook error in front' do
      let(:stop) { 'PreToolUse:Agent hook error: time is up: x' }

      it('refuses the job') { expect(reason).to eq same }
    end

    context 'with the words in the middle' do
      let(:stop) { "1\ttime is up: stop now" }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with the words in a text' do
      let(:refusal) { { type: 'text', text: stop, is_error: true } }

      it('is silent') { expect(reason).to be_nil }
    end
  end
end
