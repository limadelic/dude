require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/minion'

module Dude
  describe Minion::Bash::Shell do
    let(:tool) { 'Bash' }
    let(:input) { { 'command' => 'ls', 'run_in_background' => true } }
    let(:data) { { 'tool_name' => tool, 'tool_input' => input } }
    let(:reason) { described_class.new(data).reason }
    let(:ask) do
      'no shell in the background for a minion: ' \
        'run it in the foreground, or report'
    end

    it('refuses a Bash in the background') { expect(reason).to eq ask }

    context 'when it is in the foreground' do
      let(:input) { { 'command' => 'ls', 'run_in_background' => false } }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with no background field' do
      let(:input) { { 'command' => 'ls' } }

      it('is silent') { expect(reason).to be_nil }
    end

    context 'with an Edit in the background' do
      let(:tool) { 'Edit' }

      it('is silent') { expect(reason).to be_nil }
    end
  end
end
