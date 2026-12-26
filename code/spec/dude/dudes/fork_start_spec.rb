require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/fork_start'
require_relative '../../../lib/dude/helpers/move_target'

require 'tmpdir'

describe Dude::Dudes::ForkStart do
  include RR::DSL

  around do |example|
    Dir.mktmpdir do |dir|
      @user = dir
      example.run
    end
  end

  let(:sut) { described_class.new('otter ⑂ kit', folder, parent, registry) }
  let(:folder) { '/fixture/dom/fig' }
  let(:parent) { Dude::Helpers::MoveTarget.new('otter', 'o1', 'fig') }
  let(:registry) { Object.new }
  let(:user) { @user }
  let(:job) { '1a2b3c4d' }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:state) { "#{user}/.claude/jobs/#{job}/state.json" }
  let(:state_text) { JSON.generate('sessionId' => session) }
  let(:unset) do
    { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }
  end
  let(:prompt) do
    'You are otter ⑂ kit now, a fork of otter. The open work stays with ' \
      'otter, and so do its running tasks, minions and loops: never start ' \
      'them again, also when a notice says that they did not finish. Say ' \
      'your name and your job in one line, then wait for your own work.'
  end
  let(:skip) { [] }
  let(:argv) do
    [
      'claude', '--bg', '--name', 'otter ⑂ kit',
      '--resume', 'o1', '--fork-session', *skip, prompt
    ]
  end
  let(:ok) { true }
  let(:status) { Object.new }
  let(:out) { "backgrounded · #{job} · otter ⑂ kit\n" }
  let(:err) { '' }

  before do
    stub(Dir).home { user }
    stub(Dir).exist? { true }
    stub(status).success? { ok }
    stub(Dude::Dudes::ResumeFlags).flags('otter ⑂ kit', registry, 'o1') { skip }
    FileUtils.mkdir_p(File.dirname(state))
    File.write(state, state_text)
    stub(Dude::Child).capture3(unset, *argv, chdir: folder) do
      [out, err, status]
    end
  end

  it 'runs claude to fork the parent session in the folder' do
    mock(Dude::Child).capture3(unset, *argv, chdir: folder) do
      [out, err, status]
    end
    sut.call
  end

  it 'returns the session id of the job' do
    expect(sut.call).to eq session
  end

  context 'when the parent is skipped' do
    let(:skip) { ['--dangerously-skip-permissions'] }

    it 'adds the skip flag after the fork session' do
      mock(Dude::Child).capture3(unset, *argv, chdir: folder) do
        [out, err, status]
      end
      sut.call
    end
  end

  context 'when the state file is missing' do
    before { FileUtils.mv(state, File.join(user, 'moved.json')) }

    it 'raises that the job has no state' do
      expect { sut.call }
        .to raise_error(Dude::Dudes::Start::Failed, "no state for job #{job}")
    end
  end
end
