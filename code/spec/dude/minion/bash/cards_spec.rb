require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/minion/bash/cards'

module Dude
  describe Minion::Bash::Cards do
    let(:message) { 'cards are for @robin, type dude robin WORDS' }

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
      it { expect(agent('run `gh project item-list 1`')).to eq message }
      it { expect(bash('gh --repo=acme/app issue list')).to eq message }
      it { expect(bash('echo x; gh issue list')).to eq message }
      it { expect(bash('(gh issue list)')).to eq message }
      it { expect(bash('X=1 gh issue list')).to eq message }
      it { expect(bash('echo "$(gh issue list)"')).to eq message }
      it { expect(bash('echo `gh issue list`')).to eq message }
      it { expect(bash("echo hi\ngh issue list")).to eq message }
      it { expect(bash('for x in 1; do gh issue list; done')).to eq message }
      it { expect(bash('if gh issue list; then echo; fi')).to eq message }
      it { expect(bash('echo a | xargs -n1 gh issue list')).to eq message }
      it { expect(bash('echo a | xargs -n 1 gh issue list')).to eq message }
      it { expect(bash('time gh issue list')).to eq message }
      it { expect(bash('env X=1 gh issue list')).to eq message }
      it { expect(bash('{ gh issue list; }')).to eq message }
      it { expect(bash('! gh issue list')).to eq message }
      it { expect(bash('echo "$(gh issue view "$N")"')).to eq message }
      it { expect(bash("x=\"$(gh issue list --jq 'map(.)')\"")).to eq message }
      it { expect(bash('bash -c "gh issue list"')).to eq message }
      it { expect(bash("sh -c 'gh issue list'")).to eq message }
      it { expect(bash('zsh -lc "gh issue list"')).to eq message }
      it { expect(bash('gh -R "acme/app" issue list')).to eq message }
      it { expect(bash('gh --repo="acme/app" issue list')).to eq message }
      it { expect(bash("cd /x && \\\ngh issue list")).to eq message }
      it { expect(bash('bash -euo pipefail -c "gh issue list"')).to eq message }
      it { expect(bash('eval "gh issue list"')).to eq message }
    end

    context 'with the text of a card command' do
      it { expect(bash('echo gh issue view 7')).to be_nil }
      it { expect(bash('echo "gh issue list"')).to be_nil }
      it { expect(bash('git commit -m "gh issue list $(cat t)"')).to be_nil }
      it { expect(bash('git commit -m "gh issue list"')).to be_nil }
      it { expect(bash("grep 'gh issue' notes")).to be_nil }
      it { expect(bash('grep gh issue notes')).to be_nil }
      it { expect(bash('git log --grep="gh issue"')).to be_nil }
      it { expect(bash("cat <<'EOF'\ngh issue list\nEOF")).to be_nil }
      it { expect(bash("git grep -e 'x' -e 'gh issue list'")).to be_nil }
      it { expect(bash('echo ok # gh issue list')).to be_nil }
      it { expect(bash(%(git commit -m "sh -c 'gh issue list'"))).to be_nil }
      it { expect(bash('sh build.sh && grep -c "gh issue 7" notes')).to be_nil }
      it { expect(bash("gh pr <<'EOF'\nsh -c 'gh issue list'\nEOF")).to be_nil }
    end

    context 'with other gh and gh in a word' do
      it { expect(bash('gh pr list')).to be_nil }
      it { expect(bash('gh run view 1')).to be_nil }
      it { expect(bash('gh api repos/acme/app/actions/runs')).to be_nil }
      it { expect(bash('git log')).to be_nil }
      it { expect(agent('the issue of the human')).to be_nil }
      it { expect(bash('tough issue list')).to be_nil }
      it { expect(bash('high project plan')).to be_nil }
    end

    context 'with a tool that is no shell or agent' do
      it { expect(reason('Read', { 'command' => 'gh issue list' })).to be_nil }
    end

    context 'with a tool input that is no hash' do
      it { expect(reason('Bash', nil)).to be_nil }
    end

    context 'with the owner' do
      it { expect(bash('gh issue list', name: 'robin')).to be_nil }
      it { expect(bash('gh issue list', name: 'robin ⑂ dew')).to be_nil }
      it { expect(bash('gh issue list', name: 'robin2')).to eq message }
      it { expect(bash('gh issue list', owner: nil)).to be_nil }
      it { expect(agent('run `gh issue view 7`', name: 'robin')).to be_nil }
      it { expect(agent('run `gh issue view 7`', owner: nil)).to be_nil }
    end
  end
end
