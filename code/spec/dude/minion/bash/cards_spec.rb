require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/minion/bash/cards'

module Dude
  describe Minion::Bash::Cards do
    let(:message) { 'cards are for @robin, send it to them' }

    def reason(tool, input, owner: 'robin', name: 'finch')
      data = { 'tool_name' => tool, 'tool_input' => input }
      described_class.new(owner, name, data).reason
    end

    def bash(text, **) = reason('Bash', { 'command' => text }, **)

    def agent(text, **) = reason('Agent', { 'prompt' => text }, **)

    context 'with gh issue or gh project' do
      it { expect(bash('gh issue list')).to eq message }
      it { expect(bash('gh project item-list 1 --owner acme')).to eq message }
      it { expect(bash('gh -R acme/app issue list')).to eq message }
      it { expect(bash('gh issue -R acme/app list')).to eq message }
      it { expect(bash('gh --repo acme/app issue list')).to eq message }
      it { expect(bash('cd x && gh issue view 7')).to eq message }
      it { expect(agent('run `gh issue view 7`')).to eq message }
    end

    context 'with other gh and git' do
      it { expect(bash('gh pr list')).to be_nil }
      it { expect(bash('gh run view 1')).to be_nil }
      it { expect(bash('gh api repos/acme/app/actions/runs')).to be_nil }
      it { expect(bash('git log')).to be_nil }
      it { expect(agent('the issue of the human')).to be_nil }
      it { expect(bash('tough issue list')).to be_nil }
      it { expect(bash('high project plan')).to be_nil }
    end

    context 'with the owner' do
      it { expect(bash('gh issue list', name: 'robin')).to be_nil }
      it { expect(bash('gh issue list', name: 'robin ⑂ dew')).to be_nil }
      it { expect(bash('gh issue list', name: 'robin2')).to eq message }
      it { expect(bash('gh issue list', owner: nil)).to be_nil }
    end
  end
end
