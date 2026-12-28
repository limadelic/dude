require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/forks/start'

describe Dude::Dudes::Forks::Start do
  include RR::DSL

  let(:sut) { described_class.new('otter ⑂ kit', folder, parent, registry) }
  let(:folder) { '/fixture/dom/fig' }
  let(:parent) { Object.new }
  let(:registry) { Object.new }
  let(:user) { '/fixture/home/otter' }
  let(:job) { '1a2b3c4d' }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:state) { "#{user}/.claude/jobs/#{job}/state.json" }
  let(:failed) { Dude::Dudes::Birth::Start::Failed }
  let(:file) { Object.new }
  let(:stored) { { 'sessionId' => session } }
  let(:prompt) do
    'You are otter ⑂ kit now, a fork of otter. The open work stays with ' \
      'otter, and so do its running tasks, minions and loops: never start ' \
      'them again, also when a notice says that they did not finish. Say ' \
      'your name and your job in one line, then wait for your own work.'
  end
  let(:skip) { [] }
  let(:argv) do
    [
      '--bg', '--name', 'otter ⑂ kit',
      '--resume', 'o1', '--fork-session', *skip, prompt
    ]
  end

  before do
    stub(parent).id { 'o1' }
    stub(parent).name { 'otter' }
    stub(Dir).home { user }
    stub(Dude::Dudes::ResumeFlags).flags('otter ⑂ kit', registry, 'o1') { skip }
    stub(Dude::JsonFile).new(state) { file }
    stub(file).read { stored }
  end

  context 'when claude is run' do
    before do
      mock(Dude::Dudes::Sleep::Run::Id).launch(*argv, chdir: folder) { job }
    end

    it('runs claude to fork the parent session in the folder') { sut.call }
  end

  context 'when the job is launched' do
    before do
      stub(Dude::Dudes::Sleep::Run::Id).launch(*argv, chdir: folder) { job }
    end

    it 'returns the session id of the job' do
      expect(sut.call).to eq session
    end

    context 'when the state file is missing' do
      before { stub(file).read { nil } }

      it 'raises that the job has no state' do
        expect { sut.call }.to raise_error(failed, 'the session did not start')
      end
    end
  end

  context 'when the parent is skipped' do
    let(:skip) { ['--dangerously-skip-permissions'] }

    before do
      mock(Dude::Dudes::Sleep::Run::Id).launch(*argv, chdir: folder) { job }
    end

    it('adds the skip flag after the fork session') { sut.call }
  end
end
