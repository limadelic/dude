require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/start'

describe Dude::Dudes::Birth::Start do
  include RR::DSL

  let(:sut) { described_class.new(name, folder, home) }
  let(:name) { 'robin' }
  let(:folder) { '/fixture/dom/fig' }
  let(:home) { '/fixture/home/robin' }
  let(:user) { '/fixture/user' }
  let(:job) { '1a2b3c4d' }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:state) { "#{user}/.claude/jobs/#{job}/state.json" }
  let(:file) { Object.new }
  let(:stored) { { 'sessionId' => session } }
  let(:failed) { Dude::Dudes::Claude::Failed }
  let(:unset) do
    {
      'ANTHROPIC_MODEL' => nil,
      'CLAUDE_CODE_SUBAGENT_MODEL' => nil
    }
  end
  let(:argv) do
    [
      'claude', '--bg', '--name', name,
      '--settings', hooks(home, 'CLAUDE.md', 'CLAUDE.local.md'),
      '--dangerously-skip-permissions',
      'Say your name and your job in one line.'
    ]
  end
  let(:ok) { true }
  let(:status) { Object.new }
  let(:out) { "backgrounded · #{job} · robin\n" }
  let(:err) { '' }

  before do
    stub(Dude::Bin).path { '/fixture/bin/dude' }
    stub(Dir).home { user }
    stub(Dude::Launch::Child).folder?(folder) { true }
    stub(status).success? { ok }
    stub(Dude::JsonFile).new(state) { file }
    stub(file).read { stored }
    mock(Dude::Launch::Child).capture3(unset, *argv, chdir: folder) do
      [out, err, status]
    end
  end

  def start
    sut.call
  end

  def hooks(dir, *files)
    list = files.map { |file| hook(dir, file) }
    JSON.generate('hooks' => { 'SessionStart' => [{ 'hooks' => list }] })
  end

  def hook(dir, file)
    command = "/fixture/bin/dude home_file #{dir}/#{file}"
    { 'type' => 'command', 'command' => command }
  end

  it('runs claude with the arguments and no model') { sut.call }

  it('returns the session id of the job') { expect(start).to eq(session) }

  context 'when claude prints lines after the job line' do
    let(:out) { "backgrounded · #{job} · robin\nhint one\nhint two\n" }

    it('returns the id after the hints') { expect(start).to eq(session) }
  end

  context 'when the state file is missing' do
    let(:stored) { nil }
    let(:text) { 'the session did not start' }

    it('raises for no state') { expect { start }.to raise_error(failed, text) }
  end

  context 'when the state file is broken' do
    let(:stored) { raise JSON::ParserError }
    let(:parse) { JSON::ParserError }

    it('raises the parse error') { expect { start }.to raise_error(parse) }
  end

  context 'when claude fails' do
    let(:ok) { false }
    let(:err) { "starting\nno room\n" }
    let(:text) { 'no room' }

    it('raises the last line') { expect { start }.to raise_error(failed, text) }
  end

  context 'when claude gives no job id' do
    let(:out) { "started\n" }
    let(:text) { 'claude gave no job id' }

    it('raises for no job id') { expect { start }.to raise_error(failed, text) }
  end
end

describe Dude::Dudes::Birth::Start, '.settings' do
  include RR::DSL

  before { stub(Dude::Bin).path { '/fixture/bin/dude' } }

  let(:home) { '/fixture/home/robin' }
  let(:one) { hooks(home, 'CLAUDE.md') }
  let(:both) { hooks(home, 'CLAUDE.md', 'CLAUDE.local.md') }
  let(:spaced) { hooks('/fixture/my\\ home', 'CLAUDE.md') }
  let(:one_file) { described_class.settings(home, %w[CLAUDE.md]) }
  let(:defaults) { described_class.settings(home) }
  let(:escaped) { described_class.settings('/fixture/my home', %w[CLAUDE.md]) }

  def hooks(dir, *files)
    list = files.map { |file| hook(dir, file) }
    JSON.generate('hooks' => { 'SessionStart' => [{ 'hooks' => list }] })
  end

  def hook(dir, file)
    command = "/fixture/bin/dude home_file #{dir}/#{file}"
    { 'type' => 'command', 'command' => command }
  end

  it('gives one hook for one file') { expect(one_file).to eq(one) }

  it('gives a hook for each default file') { expect(defaults).to eq(both) }

  it('escapes a space in the home') { expect(escaped).to eq(spaced) }
end
