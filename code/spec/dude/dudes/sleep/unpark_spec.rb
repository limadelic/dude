require_relative '../../../../lib/dude/bin'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/unpark'
require_relative '../../../../lib/dude/dudes/sleep/park'
require_relative '../../../../lib/dude/dudes/birth/transcript_file'
require 'fileutils'

describe Dude::Dudes::Sleep::Unpark do
  include RR::DSL

  let(:sut) { described_class.new('robin', parked, nil, registry) }
  let(:parked) { Dude::Dudes::Sleep::Parked.new(path) }
  let(:home) { '/fixture/home/robin' }
  let(:known) { {} }
  let(:registry) do
    Object.new.tap { |roster| stub(roster).known_rows { known } }
  end
  let(:disk) { ["#{home}/CLAUDE.md"] }
  let(:settings) do
    hook = {
      'type' => 'command',
      'command' => "#{Dude::Bin.path} home_file #{home}/CLAUDE.md"
    }
    JSON.generate('hooks' => { 'SessionStart' => [{ 'hooks' => [hook] }] })
  end
  let(:path) { '/fixture/.claude/dude/off.json' }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:cwd) { '/fixture/dom/robin' }
  let(:rows) { { 'robin' => { 'id' => session, 'cwd' => cwd } } }
  let(:unset) do
    {
      'ANTHROPIC_MODEL' => nil,
      'CLAUDE_CODE_SUBAGENT_MODEL' => nil
    }
  end
  let(:status) { Object.new }
  let(:ok) { true }
  let(:out) { "backgrounded · 1a2b3c4d · robin\n" }
  let(:err) { '' }
  let(:files) { {} }
  let(:exists) { true }
  let(:transcript) { Object.new }
  let(:transcript_ok) { true }

  before do
    stub(Dir).exist? { exists }
    stub(Dude::Dudes::Birth::TranscriptFile).new(session) { transcript }
    stub(transcript).exist? { transcript_ok }
    stub(File).exist?(path) { files.key?(path) }
    stub(JSON).load_file(path) { JSON.parse(files.fetch(path)) }
    stub(FileUtils).mkdir_p
    stub(File).write { |file, content| files[file] = content }
    stub(File).rename { |from, to| files[to] = files.delete(from) }
    files[path] = JSON.generate(rows)
    stub(Dude::Launch::Child).capture3 { [out, err, status] }
    stub(File).file? { |file| disk.include?(file) }
    stub(status).success? { ok }
  end

  it 'resumes the saved session under its name in its saved folder' do
    mock(Dude::Launch::Child).capture3(
      unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
      chdir: cwd
    ) { [out, err, status] }
    sut.call
  end

  context 'when a dead dude was parked with its flags' do
    let(:flag) { '--dangerously-skip-permissions' }

    before do
      Dude::Dudes::Sleep::Parked.new(path).save(
        'robin', session, cwd, [flag],
        {}
      )
    end

    it 'resumes the same session in its folder with its flags' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        flag, chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the saved flags hold the name and the settings' do
    let(:rows) do
      {
        'robin' => {
          'id' => session, 'cwd' => cwd,
          'flags' => ['--name', 'robin', '--settings', 'saved.json']
        }
      }
    end

    it 'resumes with no second name and no second settings' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--resume', session,
        '--name', 'robin', '--settings', 'saved.json',
        chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  it 'keeps the row until the caller forgets it and returns the job id' do
    expect(sut.call).to eq('1a2b3c4d')
    expect(parked.read).to eq(rows)
  end

  context 'when claude prints no job id' do
    let(:out) { "no job\n" }

    it 'raises that claude gave no job id' do
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Failed, 'claude gave no job id')
    end
  end

  context 'when claude fails' do
    let(:ok) { false }
    let(:err) { "no room\n" }

    it 'raises the last line and keeps the row' do
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Failed, 'no room')
      expect(parked.read).to eq(rows)
    end
  end

  context 'when the session has no transcript' do
    let(:transcript_ok) { false }

    it 'raises that there is no transcript and keeps the row' do
      dont_allow(Dude::Launch::Child).capture3
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Failed, "no transcript #{session}")
      expect(parked.read).to eq(rows)
    end
  end

  context 'when the folder of the row is gone' do
    let(:exists) { false }

    it 'raises that there is no folder and keeps the row' do
      dont_allow(Dude::Launch::Child).capture3
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Failed, "no folder #{cwd}")
      expect(parked.read).to eq(rows)
    end
  end

  context 'when the row has flags' do
    let(:rows) do
      {
        'robin' => {
          'id' => session, 'cwd' => cwd,
          'flags' => ['--add-dir', cwd, '--model', 'opus']
        }
      }
    end

    it 'resumes with the flags after the resume' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--add-dir', cwd, '--model', 'opus', chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the flags have no --dangerously-skip-permissions' do
    let(:rows) do
      {
        'robin' => {
          'id' => session, 'cwd' => cwd, 'flags' => ['--model', 'opus']
        }
      }
    end

    it 'resumes without it' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--model', 'opus', chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the saved flags have the name' do
    let(:rows) do
      {
        'robin' => {
          'id' => session, 'cwd' => cwd,
          'flags' => ['--name', 'robin', '--model', 'opus']
        }
      }
    end

    it 'resumes with the name once' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--resume', session,
        '--name', 'robin', '--model', 'opus', chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the roster has the home of the dude' do
    let(:known) { { 'robin' => { 'home' => home } } }

    it 'resumes with the settings of the home after the flags' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--settings', settings, chdir: cwd
      ) { [out, err, status] }
      sut.call
    end

    context 'when the saved flags have the settings' do
      let(:rows) do
        {
          'robin' => {
            'id' => session, 'cwd' => cwd,
            'flags' => ['--settings', settings, '--model', 'opus']
          }
        }
      end

      it 'resumes with the settings once, unchanged' do
        mock(Dude::Launch::Child).capture3(
          unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
          '--settings', settings, '--model', 'opus', chdir: cwd
        ) { [out, err, status] }
        sut.call
      end
    end
  end

  context 'when a dead dude is removed for rm and then comes back' do
    let(:skip) { '--dangerously-skip-permissions' }
    let(:state) { '/fixture/.claude/jobs/1a2b3c4d/state.json' }
    let(:dead) do
      {
        'name' => 'robin', 'sessionId' => session, 'id' => '1a2b3c4d',
        'cwd' => cwd, 'status' => 'idle'
      }
    end
    let(:seat) { Object.new }
    let(:finder) { Object.new }
    let(:none) { Object.new }
    let(:keep) { Object.new }
    let(:scratch) { Object.new }

    before do
      stub(Dude::Launch::Child).capture2('claude', 'agents', '--json') do
        ['[]', '', status]
      end
      stub(Dude::Launch::Child).capture2(
        'claude', 'agents', '--all', '--json'
      ) do
        [JSON.generate([dead]), '', status]
      end
      stub(Dude::Job::Find).new('sessionId', session) { finder }
      stub(finder).call { state }
      stub(Dude::Job::Find).new('resumeSessionId', session) { none }
      stub(none).call
      flags = ['--name', 'robin', skip]
      stub(JSON).load_file(state) { { 'respawnFlags' => flags } }
      stub(Dude::Dudes::Sleep::Run::Keep).new(state) { keep }
      stub(keep).snapshot { {} }
      stub(Dude::Dudes::Sleep::Scratch).new('1a2b3c4d') { scratch }
      stub(scratch).park
      stub(seat).call
    end

    it 'comes back with the same session, folder and flag, once' do
      park = Dude::Dudes::Sleep::Park.new(
        'robin', session, parked, seat,
        dead: true
      )
      park.call
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        skip, chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the dude has no row' do
    let(:rows) { {} }

    it 'runs nothing and returns nil' do
      dont_allow(Dude::Launch::Child).capture3
      expect(sut.call).to be_nil
    end
  end

  context 'when the dude has no row and no registry is given' do
    let(:rows) { {} }
    let(:sut) { described_class.new('robin', parked) }

    it 'reads no roster' do
      dont_allow(Dude::Dudes::ResumeFlags).default_registry
      expect(sut.call).to be_nil
    end
  end

  context 'when the saved flags have the name as one token' do
    let(:rows) do
      {
        'robin' => {
          'id' => session, 'cwd' => cwd,
          'flags' => ['--name=robin', '--model', 'opus']
        }
      }
    end

    it 'resumes with the name once' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--resume', session,
        '--name=robin', '--model', 'opus', chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the saved flags have the settings as one token' do
    let(:known) { { 'robin' => { 'home' => home } } }
    let(:rows) do
      {
        'robin' => {
          'id' => session, 'cwd' => cwd,
          'flags' => ["--settings=#{settings}", '--model', 'opus']
        }
      }
    end

    it 'resumes with the settings once, unchanged' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        "--settings=#{settings}", '--model', 'opus', chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the row has a home and no settings flag' do
    let(:known) { { 'robin' => { 'home' => home } } }
    let(:rows) do
      {
        'robin' => {
          'id' => session, 'cwd' => cwd, 'flags' => ['--model', 'opus']
        }
      }
    end

    it 'resumes with the settings and no skip flag' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--model', 'opus', '--settings', settings, chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the home has both files on disk' do
    let(:known) { { 'robin' => { 'home' => home } } }
    let(:disk) { ["#{home}/CLAUDE.md", "#{home}/CLAUDE.local.md"] }
    let(:both) do
      hooks = %w[CLAUDE.md CLAUDE.local.md].map do |file|
        {
          'type' => 'command',
          'command' => "#{Dude::Bin.path} home_file #{home}/#{file}"
        }
      end
      JSON.generate('hooks' => { 'SessionStart' => [{ 'hooks' => hooks }] })
    end

    it 'resumes with the settings that hold both hooks' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--settings', both, chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the saved flags have no skip and the transcript says bypass' do
    let(:flags) { ['--model', 'opus'] }
    let(:rows) do
      { 'robin' => { 'id' => session, 'cwd' => cwd, 'flags' => flags } }
    end
    let(:claude) { '/fixture' }
    let(:transcript_path) do
      "#{claude}/.claude/projects/-fixture-dom-robin/#{session}.jsonl"
    end
    let(:reader) do
      Object.new.tap { |read| stub(read).call { 'bypassPermissions' } }
    end
    let(:nothing) { Object.new.tap { |finder| stub(finder).call { nil } } }

    before do
      stub(Dir).home { claude }
      stub(File).mtime { Time.at(0) }
      stub(Dir).glob("#{claude}/.claude/projects/*/#{session}.jsonl") do
        [transcript_path]
      end
      stub(Dude::Job::Find).new('sessionId', session) { nothing }
      stub(Dude::Job::Find).new('resumeSessionId', session) { nothing }
      stub(Dude::Transcript::PermissionMode).new(transcript_path) { reader }
    end

    it 'resumes without the skip flag' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--model', 'opus', chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the row has no flags and its transcript says bypass' do
    let(:rows) { { 'robin' => { 'id' => session, 'cwd' => cwd } } }
    let(:claude) { '/fixture' }
    let(:transcript_path) do
      "#{claude}/.claude/projects/-fixture-dom-robin/#{session}.jsonl"
    end
    let(:reader) do
      Object.new.tap { |read| stub(read).call { 'bypassPermissions' } }
    end
    let(:nothing) { Object.new.tap { |finder| stub(finder).call { nil } } }

    before do
      stub(Dir).home { claude }
      stub(File).mtime { Time.at(0) }
      stub(Dir).glob("#{claude}/.claude/projects/*/#{session}.jsonl") do
        [transcript_path]
      end
      stub(Dude::Job::Find).new('sessionId', session) { nothing }
      stub(Dude::Job::Find).new('resumeSessionId', session) { nothing }
      stub(Dude::Transcript::PermissionMode).new(transcript_path) { reader }
    end

    it 'resumes with the skip flag' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--dangerously-skip-permissions', chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the saved flags have the skip flag' do
    let(:rows) do
      {
        'robin' => {
          'id' => session, 'cwd' => cwd,
          'flags' => ['--dangerously-skip-permissions']
        }
      }
    end

    it 'resumes with the skip flag once' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--dangerously-skip-permissions', chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the saved flags have the permission mode bypass' do
    let(:rows) do
      {
        'robin' => {
          'id' => session, 'cwd' => cwd,
          'flags' => ['--permission-mode', 'bypassPermissions']
        }
      }
    end

    it 'resumes with the permission mode once' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--permission-mode', 'bypassPermissions', chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the saved flags are [] and the transcript says bypass' do
    let(:rows) do
      { 'robin' => { 'id' => session, 'cwd' => cwd, 'flags' => [] } }
    end
    let(:claude) { '/fixture' }
    let(:transcript_path) do
      "#{claude}/.claude/projects/-fixture-dom-robin/#{session}.jsonl"
    end
    let(:reader) do
      Object.new.tap { |read| stub(read).call { 'bypassPermissions' } }
    end
    let(:nothing) { Object.new.tap { |finder| stub(finder).call { nil } } }

    before do
      stub(Dir).home { claude }
      stub(File).mtime { Time.at(0) }
      stub(Dir).glob("#{claude}/.claude/projects/*/#{session}.jsonl") do
        [transcript_path]
      end
      stub(Dude::Job::Find).new('sessionId', session) { nothing }
      stub(Dude::Job::Find).new('resumeSessionId', session) { nothing }
      stub(Dude::Transcript::PermissionMode).new(transcript_path) { reader }
    end

    it 'resumes with no skip flag' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        chdir: cwd
      ) { [out, err, status] }
      sut.call
    end
  end
end
