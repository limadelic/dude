require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/start'

require 'tmpdir'

describe Dude::Dudes::Birth::Start do
  include RR::DSL

  around do |example|
    Dir.mktmpdir do |dir|
      @user = dir
      example.run
    end
  end

  let(:sut) { described_class.new(name, folder, home) }
  let(:name) { 'robin' }
  let(:folder) { '/fixture/dom/fig' }
  let(:home) { '/fixture/home/robin' }
  let(:user) { @user }
  let(:job) { '1a2b3c4d' }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:state) { "#{user}/.claude/jobs/#{job}/state.json" }
  let(:state_text) { JSON.generate('sessionId' => session) }
  let(:unset) do
    {
      'ANTHROPIC_MODEL' => nil,
      'CLAUDE_CODE_SUBAGENT_MODEL' => nil
    }
  end
  let(:hook) do
    lambda do |file|
      { 'type' => 'command', 'command' => "#{Dude::Bin.path} home_file #{home}/#{file}" }
    end
  end
  let(:settings) do
    JSON.generate(
      'hooks' => {
        'SessionStart' => [
          { 'hooks' => [hook.call('CLAUDE.md'), hook.call('CLAUDE.local.md')] }
        ]
      }
    )
  end
  let(:argv) do
    [
      'claude', '--bg', '--name', name,
      '--settings', settings,
      '--dangerously-skip-permissions',
      'Say your name and your job in one line.'
    ]
  end
  let(:ok) { true }
  let(:status) { Object.new }
  let(:out) { "backgrounded · #{job} · robin\n" }
  let(:err) { '' }

  before do
    stub(Dir).home { user }
    stub(Dir).exist? { true }
    stub(status).success? { ok }
    FileUtils.mkdir_p(File.dirname(state))
    File.write(state, state_text)
    stub(Dude::Launch::Child).capture3(unset, *argv, chdir: folder) do
      [out, err, status]
    end
  end

  it 'runs claude in the folder with the arguments and no model' do
    mock(Dude::Launch::Child).capture3(unset, *argv, chdir: folder) do
      [out, err, status]
    end
    sut.call
  end

  it 'returns the session id of the job' do
    expect(sut.call).to eq session
  end

  context 'when claude prints lines after the job line' do
    let(:out) { "backgrounded · #{job} · robin\nhint one\nhint two\n" }

    it 'returns the session id of the job' do
      expect(sut.call).to eq session
    end
  end

  context 'when the state file has emoji and the locale is US-ASCII' do
    around do |example|
      locale = Encoding.default_external
      Encoding.default_external = Encoding::US_ASCII
      example.run
    ensure
      Encoding.default_external = locale
    end

    let(:state_text) do
      JSON.generate('sessionId' => session, 'name' => "🦦 ⑂")
    end

    it 'returns the session id of the job' do
      expect(sut.call).to eq session
    end
  end

  context 'when the state file is missing' do
    before { FileUtils.mv(state, File.join(user, 'moved.json')) }

    it 'raises that the job has no state' do
      expect { sut.call }
        .to raise_error(
          Dude::Dudes::Birth::Start::Failed, "no state for job #{job}"
        )
    end
  end

  context 'when claude fails' do
    let(:ok) { false }
    let(:err) { "starting\nno room\n" }

    it 'raises the last line that claude printed' do
      expect { sut.call }
        .to raise_error(Dude::Dudes::Birth::Start::Failed, 'no room')
    end
  end

  context 'when claude gives no job id' do
    let(:out) { "started\n" }

    let(:failed) { Dude::Dudes::Birth::Start::Failed }

    it('raises that claude gave no job id') do
      expect { sut.call }.to raise_error(failed, 'claude gave no job id')
    end
  end
end

describe Dude::Dudes::Birth::Start, '.settings' do
  include RR::DSL

  before { stub(Dude::Bin).path { '/fixture/bin/dude' } }

  let(:home) { '/fixture/home/robin' }
  let(:command) { "/fixture/bin/dude home_file #{home}/CLAUDE.md" }
  let(:hook) { { 'type' => 'command', 'command' => command } }
  let(:settings) do
    { 'hooks' => { 'SessionStart' => [{ 'hooks' => [hook] }] } }
  end

  it 'gives the text of one hook for CLAUDE.md' do
    expect(described_class.settings(home, ['CLAUDE.md']))
      .to eq(JSON.generate(settings))
  end
end
