require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/fork_creation'

describe Dude::Dudes::ForkCreation do
  include RR::DSL

  let(:dude) { Struct.new(:name, :id, :dom).new('otter', 'o1', 'fig') }
  let(:sut) { described_class.new(dude, 'kit', registry) }
  let(:registry) { Object.new }
  let(:writer) { Object.new }
  let(:start) { Object.new }
  let(:waiter) { Object.new }
  let(:jobs) { Object.new }
  let(:sorter) { Object.new }
  let(:local_path) { nil }
  let(:transcript) { true }
  let(:calls) { [] }

  before do
    stub(Dude::Dudes::ResumeFlags).default_registry { registry }
    stub(Dude::Dudes::FreshJobs).ids { ['job0'] }
    stub(Dude::Dudes::FreshJobs).new('otter ⑂ kit', ['job0']) { jobs }
    stub(jobs).drop { calls << :jobs }
    stub(Dude::Dudes::StartFolder).of('otter', 'fig', registry) do
      '/fixture/fig'
    end
    stub(Dude::Local::Resolver).path_of(anything, known: true) { local_path }
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).add
    stub(writer).drop('silos', 'otter ⑂ kit')
    stub(Dude::Dudes::ForkStart)
      .new('otter ⑂ kit', '/fixture/fig', dude, anything) { start }
    stub(start).call { 'k9' }
    stub(Dude::Dudes::TranscriptWait).new('k9') { waiter }
    stub(waiter).call { transcript }
    stub(Dude::Dudes::Paint).job_of('o1') { nil }
    stub(Dude::Dom::Sort).new('fig') { sorter }
    stub(sorter).call
  end

  describe '#call' do
    it 'prints that the fork is made' do
      expect { sut.call }.to output("made: otter ⑂ kit\n").to_stdout
    end

    it 'sorts the fork in the dom of its parent' do
      mock(Dude::Dom::Sort).new('fig') { sorter }
      mock(sorter).call
      expect { expect(sut.call).to be true }.not_to output.to_stderr
    end

    context 'when the parent has no dom' do
      let(:dude) { Struct.new(:name, :id, :dom).new('otter', 'o1', nil) }

      before do
        stub(Dude::Dudes::StartFolder).of('otter', nil, registry) do
          '/fixture/fig'
        end
      end

      it 'does not sort and still makes the fork' do
        dont_allow(Dude::Dom::Sort).new
        expect { sut.call }.to output("made: otter ⑂ kit\n").to_stdout
      end
    end

    context 'when the start fails' do
      before do
        stub(start).call { raise Dude::Dudes::Claude::Failed, 'no room' }
      end

      it 'prints the failed line to stderr and returns false' do
        expect { expect(sut.call).to be false }
          .to output("failed: otter ⑂ kit: no room\n").to_stderr
      end

      it 'drops the row and the job' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        mock(jobs).drop
        expect { sut.call }
          .to output("failed: otter ⑂ kit: no room\n").to_stderr
      end
    end

    context 'when the transcript does not come in time' do
      let(:transcript) { false }

      it 'drops the row and the job' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        mock(jobs).drop
        expect { sut.call }
          .to output("failed: otter ⑂ kit: no transcript for otter ⑂ kit\n")
          .to_stderr
      end
    end

    context 'when the session is the one of the parent' do
      before { stub(start).call { 'o1' } }

      it 'drops the row and the job' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        expect { sut.call }
          .to output("failed: otter ⑂ kit: otter ⑂ kit got no own session\n")
          .to_stderr
      end
    end

    context 'when the local of the fork was made' do
      let(:local_path) { '/fixture/home/CLAUDE.local.kit.md' }

      before do
        stub(File).directory?('/fixture/home') { true }
        stub(File).exist?(local_path) { false }
        stub(File).write(local_path, "# otter ⑂ kit\n")
        stub(Dir).mktmpdir { '/fixture/tmp' }
        stub(start).call { raise Dude::Dudes::Claude::Failed, 'no room' }
      end

      it 'moves the local out' do
        mock(FileUtils).mv(local_path, '/fixture/tmp')
        expect { sut.call }
          .to output("failed: otter ⑂ kit: no room\n").to_stderr
      end
    end

    context 'when the local of the fork was there' do
      let(:local_path) { '/fixture/home/CLAUDE.local.kit.md' }

      before do
        stub(File).directory?('/fixture/home') { true }
        stub(File).exist?(local_path) { true }
        stub(start).call { raise Dude::Dudes::Claude::Failed, 'no room' }
      end

      it 'keeps it' do
        dont_allow(File).write
        dont_allow(FileUtils).mv
        expect { sut.call }
          .to output("failed: otter ⑂ kit: no room\n").to_stderr
      end
    end

    context 'when claude is not on the path' do
      before { stub(start).call { raise Dude::Dudes::Claude::Missing } }

      it 'drops the row and the job, then raises again' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        mock(jobs).drop
        expect { sut.call }.to raise_error(Dude::Dudes::Claude::Missing)
      end
    end

    context 'when the human stops the start' do
      before { stub(start).call { raise Interrupt } }

      it 'prints that it was interrupted and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("failed: interrupted\n").to_stderr
      end

      it 'drops the row' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        expect { sut.call }.to raise_error(SystemExit)
      end
    end
  end
end

describe Dude::Dudes::ForkCreation, 'with the rules of its parent' do
  include RR::DSL

  let(:user) { '/fixture/user' }
  let(:home) { '/fixture/home/otter' }
  let(:dude) { Struct.new(:name, :id, :dom).new('otter', 'o1', 'fig') }
  let(:sut) { described_class.new(dude, 'kit', loaded) }
  let(:parent) do
    { 'otter' => { 'id' => 'o1', 'dom' => 'fig', 'home' => home } }
  end
  let(:loaded) { Object.new.tap { |read| stub(read).known_rows { parent } } }
  let(:fresh) { Object.new.tap { |read| stub(read).known_rows { rows } } }
  let(:rows) { parent.dup }
  let(:writer) { Object.new }
  let(:nothing) { Object.new.tap { |finder| stub(finder).call { nil } } }
  let(:settings) { Dude::Dudes::Start.settings(home, ['CLAUDE.md']) }
  let(:jobs) { Object.new }
  let(:start) { Object.new }
  let(:waiter) { Object.new }
  let(:status) { Object.new }
  let(:out) { "backgrounded · a1b2c3d4 · otter ⑂ kit\n" }
  let(:sorter) { Object.new }

  before do
    stub(writer).add { |_, name, row| rows[name] = row }
    stub(Dude::Dudes::Roster).new { writer }
    stub(Dude::Dudes::ResumeFlags).default_registry { fresh }
    stub(Dir).home { user }
    stub(Dir).exist? { true }
    stub(Dir).glob(anything) { [] }
    stub(File).file? { |path| path == "#{home}/CLAUDE.md" }
    stub(JSON).load_file("#{user}/.claude/jobs/a1b2c3d4/state.json") do
      { 'sessionId' => 'k9' }
    end
    stub(Dude::Job::Find).new(anything, anything) { nothing }
    stub(Dude::Dudes::FreshJobs).ids { ['a1b2c3d4'] }
    stub(Dude::Dudes::FreshJobs).new(anything, anything) { jobs }
    stub(jobs).drop
    stub(Dude::Dudes::StartFolder).of(anything, anything, anything) { user }
    stub(Dude::Local::Resolver).path_of(anything, known: true) { nil }
    stub(Dude::Dudes::TranscriptWait).new('k9') { waiter }
    stub(waiter).call { true }
    stub(Dude::Dudes::Paint).job_of(anything) { nil }
    stub(Dude::Dom::Sort).new('fig') { sorter }
    stub(sorter).call
    stub(status).success? { true }
    mock(Dude::Child).capture3(
      anything, 'claude', '--bg', '--name', 'otter ⑂ kit',
      '--resume', 'o1', '--fork-session', '--settings', settings, anything,
      chdir: user
    ) { [out, '', status] }
  end

  it 'starts the fork with the settings of the parent CLAUDE.md' do
    expect(sut.call).to be true
  end
end
