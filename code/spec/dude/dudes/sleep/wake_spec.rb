require_relative '../../../../lib/dude/bin'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/wake'
require_relative '../../../../lib/dude/dudes/birth/transcript_file'
require_relative '../../../../lib/dude/job/find'

describe Dude::Dudes::Sleep::Wake do
  include RR::DSL

  let(:sut) { described_class.new(name, session, folder, parked, registry) }
  let(:name) { 'robin' }
  let(:parked) { Dude::Dudes::Sleep::Parked.new('/fixture/off.json') }
  let(:home) { '/fixture/home/robin' }
  let(:known) { { 'robin' => { 'home' => home } } }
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
  let(:skip) { '--dangerously-skip-permissions' }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:folder) { '/fixture/dom/fig' }
  let(:job) { '1a2b3c4d' }
  let(:cwd) { '/fixture/dom/robin' }
  let(:row) do
    {
      'name' => 'robin', 'sessionId' => session, 'id' => job,
      'cwd' => cwd, 'pid' => 4242
    }
  end
  let(:live) { [] }
  let(:all) { [] }
  let(:unset) do
    {
      'ANTHROPIC_MODEL' => nil,
      'CLAUDE_CODE_SUBAGENT_MODEL' => nil
    }
  end
  let(:ok) { true }
  let(:status) { Object.new }
  let(:out) { "backgrounded · #{job} · robin\n" }
  let(:err) { '' }
  let(:gone) { [] }
  let(:transcript) { Object.new }
  let(:transcript_ok) { true }

  before do
    stub(Dir).exist? { |path| !gone.include?(path) }
    stub(Dude::Dudes::Birth::TranscriptFile).new(session) { transcript }
    stub(transcript).exist? { transcript_ok }
    stub(Dude::Launch::Child).capture2('claude', 'agents', '--json') do
      [JSON.generate(live), '', status]
    end
    stub(Dude::Launch::Child).capture2('claude', 'agents', '--all', '--json') do
      [JSON.generate(all), '', status]
    end
    stub(Dude::Launch::Child).capture3(
      unset, 'claude', 'respawn', job, chdir: cwd
    ) do
      [out, err, status]
    end
    stub(Dude::Launch::Child).capture3(
      unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
      '--settings', settings, chdir: folder
    ) { [out, err, status] }
    stub(File).file? { |path| disk.include?(path) }
    stub(status).success? { ok }
    stub(Dude::Job::Find).new(anything, anything) { no_job }
  end

  let(:no_job) { Object.new.tap { |found| stub(found).call { nil } } }

  context 'when the session is live' do
    let(:live) { [row] }

    it 'does nothing' do
      dont_allow(Dude::Launch::Child).capture3
      sut.call
    end
  end

  context 'when the session is live and has a parked row' do
    let(:live) { [row] }

    it 'forgets the parked row and returns false' do
      mock(parked).forget('robin')
      expect(sut.call).to be false
    end
  end

  context 'when the session is live and its parked row has keys' do
    let(:live) { [row] }
    let(:keep) { Object.new }
    let(:parked_row) { { 'id' => '5e6f7a8b', 'color' => 'green' } }

    before do
      stub(Dir).home { '/fixture' }
      stub(parked).read { { 'robin' => parked_row } }
      stub(keep).restore
    end

    it 'restores the keys into the live job, then forgets the row' do
      mock(Dude::Dudes::Sleep::Run::Keep)
        .new('/fixture/.claude/jobs/1a2b3c4d/state.json') { keep }
      mock(keep).restore(parked_row)
      mock(parked).forget('robin')
      expect(sut.call).to be false
    end
  end

  context 'when the session is live and its parked job has a tmp folder' do
    let(:live) { [row] }
    let(:keep) { Object.new }
    let(:scratch) { Object.new }
    let(:parked_row) { { 'id' => '5e6f7a8b', 'job' => '7f1a2b30' } }

    before do
      stub(Dir).home { '/fixture' }
      stub(parked).read { { 'robin' => parked_row } }
      stub(Dude::Dudes::Sleep::Run::Keep).new(anything) { keep }
      stub(keep).restore
      stub(parked).forget
    end

    it 'moves the tmp folder of the parked job into the live job' do
      mock(Dude::Dudes::Sleep::Scratch).new('7f1a2b30') { scratch }
      mock(scratch).restore('1a2b3c4d')
      sut.call
    end
  end

  context 'when the session is not live and has no folder' do
    let(:folder) { nil }

    it 'raises that there is no folder and runs nothing' do
      dont_allow(Dude::Launch::Child).capture3
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Failed, 'no folder')
    end
  end

  context 'when the folder is gone' do
    let(:gone) { [folder] }

    it 'raises that the folder is gone and runs nothing' do
      dont_allow(Dude::Launch::Child).capture3
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Failed, "no folder #{folder}")
    end
  end

  context 'when the session has no transcript' do
    let(:transcript_ok) { false }

    it 'raises that there is no transcript and runs nothing' do
      dont_allow(Dude::Launch::Child).capture3
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Failed, "no transcript #{session}")
    end
  end

  context 'when the job folder of a stopped session is gone' do
    let(:all) { [row] }
    let(:gone) { [cwd] }

    it 'raises that the job folder is gone and runs nothing' do
      dont_allow(Dude::Launch::Child).capture3
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Failed, "no folder #{cwd}")
    end
  end

  context 'when a dead dude has respawnFlags' do
    let(:all) { [row.except('pid')] }

    it 'respawns the job once' do
      mock(Dude::Dudes::Claude).start('respawn', job, chdir: cwd)
      expect(sut.call).to eq(job)
    end
  end

  context 'when an old job of the same name is beside the own session' do
    let(:old) do
      {
        'name' => 'robin', 'sessionId' => 'a0ld0000-1111', 'id' => 'a0ld0000',
        'cwd' => '/fixture/old', 'state' => 'stopped'
      }
    end
    let(:all) { [old, row.except('pid')] }

    it 'respawns the own job id, not the old job' do
      mock(Dude::Dudes::Claude).start('respawn', job, chdir: cwd)
      expect(sut.call).to eq(job)
    end
  end

  context 'when a stopped session with a job has no transcript' do
    let(:all) { [row] }
    let(:transcript_ok) { false }

    it 'respawns it anyway' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', 'respawn', job, chdir: cwd
      ) do
        [out, err, status]
      end
      sut.call
    end
  end

  context 'when the folder starts with a tilde' do
    let(:folder) { '~/plum' }

    it 'resumes the session in the expanded folder' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--settings', settings,
        chdir: File.expand_path('~/plum')
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when a fork of the same name comes first in the roster' do
    let(:name) { 'walter' }
    let(:home) { '/fixture/home/walter' }
    let(:known) do
      {
        'walter ⑂ dew' => { 'parent' => 'walter', 'fork' => 'dew' },
        'walter' => { 'home' => home }
      }
    end

    it 'resumes walter with his name and his own settings' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'walter', '--resume', session,
        '--settings', settings, chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the fork of a dude comes back' do
    let(:name) { 'walter ⑂ dew' }
    let(:known) do
      {
        'walter ⑂ dew' => { 'parent' => 'walter', 'fork' => 'dew' },
        'walter' => { 'home' => '/fixture/home/walter' }
      }
    end

    it 'resumes the fork under its full name with no settings' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'walter ⑂ dew', '--resume', session,
        chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when a removed dude comes back' do
    let(:name) { 'dude2' }
    let(:home) { '/fixture/home/dude2' }
    let(:known) { { 'dude2' => { 'home' => home } } }

    it 'resumes it under the name dude2' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'dude2', '--resume', session,
        '--settings', settings, chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the session is stopped with a job' do
    let(:all) { [row] }

    it 'respawns the job in its own folder and returns the job id' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', 'respawn', job, chdir: cwd
      ) do
        [out, err, status]
      end
      expect(sut.call).to eq(job)
    end
  end

  context 'when the session is not live and resumes' do
    it 'returns the job id that claude printed' do
      expect(sut.call).to eq(job)
    end
  end

  context 'when claude prints no job id on resume' do
    let(:out) { "no job\n" }

    it 'raises that claude gave no job id' do
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Failed, 'claude gave no job id')
    end
  end

  context 'when two stopped jobs share the name' do
    let(:all) do
      [
        { 'name' => name, 'id' => 'aaaa1111', 'sessionId' => 'aaaa1111-x' },
        { 'name' => name, 'id' => 'bbbb2222', 'sessionId' => 'bbbb2222-x' }
      ]
    end

    it 'raises the ids of both and runs nothing' do
      dont_allow(Dude::Launch::Child).capture3
      expect { sut.call }.to raise_error(
        Dude::Dudes::Claude::Failed, '2 sessions: aaaa1111, bbbb2222'
      )
    end
  end

  context 'when the stopped session has no job' do
    let(:all) { [row.except('id')] }

    it 'resumes the session in the folder' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--settings', settings, chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the session is not known' do
    it 'resumes the session in the folder' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--settings', settings, chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the roster has no home for the dude' do
    let(:known) { {} }

    it 'resumes the session with no settings and no skip flag' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the home has no files on disk' do
    let(:disk) { [] }

    it 'resumes the session with no settings and no skip flag' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the parked row has the settings and no skip flag' do
    let(:parked_row) do
      { 'id' => session, 'flags' => ['--settings', settings] }
    end

    before do
      stub(parked).read { { 'robin' => parked_row } }
    end

    it 'resumes the parked job with its saved flags and no skip flag' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--settings', settings, chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the parked row has the skip flag' do
    let(:parked_row) do
      { 'id' => session, 'flags' => ['--settings', settings, skip] }
    end

    before do
      stub(parked).read { { 'robin' => parked_row } }
    end

    it 'resumes the parked job with its saved skip flag once' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--settings', settings, skip, chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when the job of the session has the skip flag' do
    let(:job_path) { '/fixture/jobs/1a2b3c4d/state.json' }
    let(:found) { Object.new.tap { |hit| stub(hit).call { job_path } } }

    before do
      stub(Dude::Job::Find).new('sessionId', session) { found }
      stub(File).read(job_path) do
        JSON.generate('respawnFlags' => [skip])
      end
    end

    it 'resumes with the settings and the skip flag once' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--settings', settings, skip, chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when only the transcript says bypass' do
    let(:transcript) { '/fixture/projects/-fixture/1f23.jsonl' }
    let(:reader) do
      Object.new.tap { |read| stub(read).call { 'bypassPermissions' } }
    end
    let(:pattern) { "/fixture/.claude/projects/*/#{session}.jsonl" }

    before do
      stub(Dir).home { '/fixture' }
      stub(Dir).glob(pattern) { [transcript] }
      stub(File).mtime(transcript) { Time.at(0) }
      stub(Dude::Transcript::PermissionMode).new(transcript) { reader }
    end

    it 'resumes with the settings and the skip flag once' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--settings', settings, skip, chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end

  context 'when claude fails' do
    let(:ok) { false }
    let(:err) { "starting\nno room ⑂🦦\n" }

    it 'raises the last line that claude printed' do
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Failed, 'no room ⑂🦦')
    end
  end

  context 'when the session is live and no registry is given' do
    let(:live) { [row] }
    let(:sut) { described_class.new(name, session, folder, parked) }

    it 'reads no roster' do
      dont_allow(Dude::Dudes::ResumeFlags).default_registry
      expect(sut.call).to be false
    end
  end

  context 'when the home has both files on disk' do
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

    it 'resumes with the settings that hold both hooks and no skip flag' do
      mock(Dude::Launch::Child).capture3(
        unset, 'claude', '--bg', '--name', 'robin', '--resume', session,
        '--settings', both, chdir: folder
      ) { [out, err, status] }
      sut.call
    end
  end
end
