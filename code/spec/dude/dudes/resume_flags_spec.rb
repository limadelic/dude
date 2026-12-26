require_relative '../../../lib/dude/bin'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/resume_flags'
require_relative '../../../lib/dude/job/find'

describe Dude::Dudes::ResumeFlags do
  include RR::DSL

  let(:home) { '/fixture/home/robin' }
  let(:known) { { 'robin' => { 'home' => home } } }
  let(:registry) do
    Object.new.tap { |roster| stub(roster).known_rows { known } }
  end
  let(:disk) { ["#{home}/CLAUDE.md", "#{home}/CLAUDE.local.md"] }
  let(:skip) { '--dangerously-skip-permissions' }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:path) { '/fixture/jobs/1a2b3c4d/state.json' }
  let(:flags) { [] }
  let(:state) { JSON.generate('respawnFlags' => flags) }
  let(:nothing) { Object.new.tap { |finder| stub(finder).call { nil } } }
  let(:finder) { Object.new.tap { |found| stub(found).call { path } } }
  let(:claude) { '/fixture' }
  let(:transcript) do
    "#{claude}/.claude/projects/-fixture-dom-robin/#{session}.jsonl"
  end
  let(:transcripts) { [] }
  let(:mode) { 'bypassPermissions' }
  let(:lines) { [JSON.generate('permissionMode' => mode)] }

  before do
    stub(File).file? { |file| disk.include?(file) }
    stub(Dude::Job::Find).new('sessionId', session) { finder }
    stub(Dude::Job::Find).new('resumeSessionId', session) { nothing }
    stub(File).read(path) { state }
    stub(Dir).home { claude }
    stub(Dir).glob("#{claude}/.claude/projects/*/#{session}.jsonl") do
      transcripts
    end
    stub(File).mtime { Time.at(0) }
  end

  context 'when another session in the folder says bypass' do
    let(:finder) { nothing }
    let(:other) do
      "#{claude}/.claude/projects/-fixture-dom-robin/9f8e7d6c-2222.jsonl"
    end
    let(:reader) { Object.new.tap { |read| stub(read).call { 'default' } } }
    let(:other_reader) do
      Object.new.tap { |read| stub(read).call { 'bypassPermissions' } }
    end
    let(:transcripts) { [transcript] }

    before do
      stub(Dude::Transcript::PermissionMode).new(transcript) { reader }
      stub(Dude::Transcript::PermissionMode).new(other) { other_reader }
    end

    it 'gives no skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  context 'when two folders hold a transcript of the session' do
    let(:finder) { nothing }
    let(:older) { "#{claude}/.claude/projects/-fixture-a/#{session}.jsonl" }
    let(:newer) { "#{claude}/.claude/projects/-fixture-b/#{session}.jsonl" }
    let(:transcripts) { [older, newer] }
    let(:bypass) do
      Object.new.tap { |read| stub(read).call { 'bypassPermissions' } }
    end
    let(:plain) do
      Object.new.tap { |read| stub(read).call { 'default' } }
    end

    before do
      stub(File).mtime(older) { Time.at(1) }
      stub(File).mtime(newer) { Time.at(2) }
      stub(Dude::Transcript::PermissionMode).new(older) { bypass }
      stub(Dude::Transcript::PermissionMode).new(newer) { plain }
    end

    it 'takes the mode of the one written last' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  context 'when there is no job and the transcript says bypass' do
    let(:finder) { nothing }
    let(:transcripts) { [transcript] }

    before { stub(Dude::Transcript::PermissionMode).new(transcript) { reader } }

    let(:reader) { Object.new.tap { |read| stub(read).call { mode } } }

    it 'gives the skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home), skip]
      )
    end

    context 'when the last mode is default' do
      let(:mode) { 'default' }

      it 'gives no skip flag' do
        expect(described_class.flags('robin', registry, session)).to eq(
          ['--settings', Dude::Dudes::Start.settings(home)]
        )
      end
    end
  end

  context 'when the job has flags with no skip and transcript says bypass' do
    let(:flags) { ['--name', 'robin'] }
    let(:transcripts) { [transcript] }

    before { stub(Dude::Transcript::PermissionMode).new(transcript) { reader } }

    let(:reader) { Object.new.tap { |read| stub(read).call { mode } } }

    it 'gives no skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  context 'when there is no job and no transcript' do
    let(:finder) { nothing }

    it 'gives no skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  context 'when the transcript of the session cannot be read' do
    let(:finder) { nothing }
    let(:transcripts) { ['/fixture/none.jsonl'] }

    it 'gives no skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  it 'gives the settings with both hooks when both files are there' do
    expect(described_class.settings('robin', registry))
      .to eq(['--settings', Dude::Dudes::Start.settings(home)])
  end

  context 'when started by hand with prompts and both files are there' do
    it 'gives the settings and no skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  context 'when started by hand with prompts and no file is there' do
    let(:disk) { [] }

    it 'gives no flags' do
      expect(described_class.flags('robin', registry, session)).to eq([])
    end
  end

  context 'when its job has the skip flag and both files are there' do
    let(:flags) { [skip] }

    it 'gives the settings and the skip flag once' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home), skip]
      )
    end
  end

  context 'when its job has the skip flag and no file is there' do
    let(:disk) { [] }
    let(:flags) { [skip] }

    it 'gives the skip flag and no settings' do
      expect(described_class.flags('robin', registry, session)).to eq([skip])
    end
  end

  context 'when its job has the permission mode as two words' do
    let(:disk) { [] }
    let(:flags) { ['--permission-mode', 'bypassPermissions'] }

    it 'gives the skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq([skip])
    end
  end

  context 'when its job has the permission mode with equals' do
    let(:disk) { [] }
    let(:flags) { ['--permission-mode=bypassPermissions'] }

    it 'gives the skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq([skip])
    end
  end

  context 'when its job has another permission mode' do
    let(:disk) { [] }
    let(:flags) { ['--permission-mode', 'acceptEdits'] }

    it 'gives no flags' do
      expect(described_class.flags('robin', registry, session)).to eq([])
    end
  end

  context 'when there is no job' do
    let(:finder) { nothing }

    it 'gives no skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  context 'when its own job file is broken and no job is found' do
    let(:finder) { nothing }
    let(:own) { "#{claude}/.claude/jobs/1f23195b/state.json" }
    let(:disk) { ["#{home}/CLAUDE.md", "#{home}/CLAUDE.local.md", own] }
    let(:transcripts) { [transcript] }
    let(:reader) { Object.new.tap { |read| stub(read).call { mode } } }

    before do
      stub(File).read(own) { '{ broken' }
      stub(Dude::Transcript::PermissionMode).new(transcript) { reader }
    end

    it 'gives no skip flag and does not ask the transcript' do
      dont_allow(Dude::Transcript::PermissionMode).new(transcript)
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  context 'when another dude job is broken and no own job is found' do
    let(:finder) { nothing }
    let(:other) { "#{claude}/.claude/jobs/9f8e7d6c/state.json" }
    let(:transcripts) { [transcript] }
    let(:reader) { Object.new.tap { |read| stub(read).call { mode } } }

    before do
      stub(File).read(other) { '{ broken' }
      stub(Dude::Transcript::PermissionMode).new(transcript) { reader }
    end

    it 'gives the skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home), skip]
      )
    end
  end

  context 'when the job file cannot be read' do
    before do
      stub(File).read(path) { raise Errno::EACCES, path }
    end

    it 'gives no skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  context 'when the first job of the session has no flag and another has it' do
    let(:other) { '/fixture/jobs/9f8e7d6c/state.json' }
    let(:other_finder) { Object.new.tap { |found| stub(found).call { other } } }

    before do
      stub(Dude::Job::Find).new('resumeSessionId', session) { other_finder }
      stub(File).read(other) { JSON.generate('respawnFlags' => [skip]) }
    end

    it 'gives no skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  context 'when the session id is nil and a job has the skip' do
    let(:disk) { [] }
    let(:flags) { [skip] }

    before do
      stub(Dude::Job::Find).new('sessionId', nil) { finder }
      stub(Dude::Job::Find).new('resumeSessionId', nil) { nothing }
    end

    it 'gives no skip flag' do
      expect(described_class.flags('robin', registry, nil)).to eq([])
    end
  end

  context 'when its job has no flags and the transcript says bypass' do
    let(:disk) { [] }
    let(:transcripts) { [transcript] }
    let(:reader) { Object.new.tap { |read| stub(read).call { mode } } }

    before { stub(Dude::Transcript::PermissionMode).new(transcript) { reader } }

    it 'gives no skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq([])
    end
  end

  context 'when the transcript is a dangling symlink' do
    let(:finder) { nothing }
    let(:dangling) { "#{claude}/.claude/projects/-fixture-x/#{session}.jsonl" }
    let(:transcripts) { [dangling] }

    before { stub(File).mtime(dangling) { raise Errno::ENOENT, dangling } }

    it 'gives no skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  context 'when started by hand with prompts and the transcript says default' do
    let(:finder) { nothing }
    let(:transcripts) { [transcript] }
    let(:mode) { 'default' }
    let(:reader) { Object.new.tap { |read| stub(read).call { mode } } }

    before { stub(Dude::Transcript::PermissionMode).new(transcript) { reader } }

    it 'gives the settings and no skip flag' do
      expect(described_class.flags('robin', registry, session)).to eq(
        ['--settings', Dude::Dudes::Start.settings(home)]
      )
    end
  end

  context 'when only one file is there' do
    let(:disk) { ["#{home}/CLAUDE.local.md"] }

    it 'gives the settings with only that hook' do
      only = Dude::Dudes::Start.settings(home, ['CLAUDE.local.md'])
      expect(described_class.settings('robin', registry))
        .to eq(['--settings', only])
    end
  end

  context 'when no file is there' do
    let(:disk) { [] }

    it 'gives no settings' do
      expect(described_class.settings('robin', registry)).to eq([])
    end
  end

  context 'when started by hand with no files and the transcript says bypass' do
    let(:disk) { [] }
    let(:finder) { nothing }
    let(:transcripts) { [transcript] }
    let(:reader) { Object.new.tap { |read| stub(read).call { mode } } }

    before { stub(Dude::Transcript::PermissionMode).new(transcript) { reader } }

    it 'gives the skip flag and no settings' do
      expect(described_class.flags('robin', registry, session)).to eq([skip])
    end

    context 'when the last mode is default' do
      let(:mode) { 'default' }

      it 'gives no flags' do
        expect(described_class.flags('robin', registry, session)).to eq([])
      end
    end
  end

  context 'when the dude has no home' do
    let(:known) { {} }

    it 'gives no settings' do
      expect(described_class.settings('robin', registry)).to eq([])
    end
  end

  context 'when the name is a fork of the dude' do
    let(:known) do
      {
        'robin' => { 'home' => home },
        'robin ⑂ kit' => { 'parent' => 'robin', 'fork' => 'kit', 'id' => 'k9' }
      }
    end
    let(:hook) { Dude::Dudes::Start.settings(home, ['CLAUDE.md']) }

    it 'gives the settings with the hook of the parent CLAUDE.md only' do
      settings = described_class.settings('robin ⑂ kit', registry)
      expect(settings).to eq(['--settings', hook])
      expect(settings.last).not_to include('CLAUDE.local.md')
    end

    context 'when the parent has no home' do
      let(:known) do
        {
          'robin' => {},
          'robin ⑂ kit' => { 'parent' => 'robin', 'fork' => 'kit' }
        }
      end

      it 'gives no settings' do
        expect(described_class.settings('robin ⑂ kit', registry)).to eq([])
      end
    end

    context 'when the parent has no CLAUDE.md' do
      let(:disk) { ["#{home}/CLAUDE.local.md"] }

      it 'gives no settings' do
        expect(described_class.settings('robin ⑂ kit', registry)).to eq([])
      end
    end
  end
end
