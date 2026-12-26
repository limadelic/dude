require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/fork_creation'

require 'tmpdir'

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
    stub(Dude::Dudes::FreshJobs).ids { ['job0'] }
    stub(Dude::Dudes::FreshJobs).new('otter ⑂ kit', ['job0']) { jobs }
    stub(jobs).drop { calls << :jobs }
    stub(Dude::Dudes::StartFolder).of('otter', 'fig', registry) { '/fixture/fig' }
    stub(Dude::Local::Resolver).path_of(anything, known: true) { local_path }
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).add
    stub(writer).drop('silos', 'otter ⑂ kit')
    stub(Dude::Dudes::ForkStart).new('otter ⑂ kit', '/fixture/fig', dude, anything) { start }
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

    context 'when the start fails' do
      before { stub(start).call { raise Dude::Dudes::Claude::Failed, 'no room' } }

      it 'prints the failed line to stderr and returns false' do
        expect { expect(sut.call).to be false }
          .to output("failed: otter ⑂ kit: no room\n").to_stderr
      end

      it 'drops the row and the job' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        mock(jobs).drop
        sut.call
      end
    end

    context 'when the transcript does not come in time' do
      let(:transcript) { false }

      it 'drops the row and the job' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        mock(jobs).drop
        expect { sut.call }.to output.to_stderr
      end
    end

    context 'when the session is the one of the parent' do
      before { stub(start).call { 'o1' } }

      it 'drops the row and the job' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        expect { sut.call }.to output.to_stderr
      end
    end

    context 'when the local of the fork was made' do
      around { |example| Dir.mktmpdir { |dir| @dir = dir; example.run } }
      let(:local_path) { File.join(@dir, 'CLAUDE.local.kit.md') }

      before { stub(start).call { raise Dude::Dudes::Claude::Failed, 'no room' } }

      it 'moves the local out' do
        expect { sut.call }.to output.to_stderr
        expect(File.exist?(local_path)).to be false
      end
    end

    context 'when the local of the fork was there' do
      around { |example| Dir.mktmpdir { |dir| @dir = dir; example.run } }
      let(:local_path) { File.join(@dir, 'CLAUDE.local.kit.md') }

      before do
        File.write(local_path, "mine\n")
        stub(start).call { raise Dude::Dudes::Claude::Failed, 'no room' }
      end

      it 'keeps it' do
        expect { sut.call }.to output.to_stderr
        expect(File.read(local_path)).to eq "mine\n"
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

  around do |example|
    Dir.mktmpdir do |dir|
      @user = dir
      example.run
    end
  end

  let(:user) { @user }
  let(:home) { File.join(user, 'home') }
  let(:roster) { File.join(user, 'roster.json') }
  let(:dude) { Struct.new(:name, :id, :dom).new('otter', 'o1', 'fig') }
  let(:sut) { described_class.new(dude, 'kit', loaded) }
  let(:loaded) { Dude::Transcript::DudeRegistry.new(roster).tap(&:load) }
  let(:settings) { Dude::Dudes::Start.settings(home, ['CLAUDE.md']) }
  let(:job) { File.join(user, '.claude', 'jobs', 'a1b2c3d4', 'state.json') }
  let(:jobs) { Object.new }
  let(:waiter) { Object.new }
  let(:status) { Object.new }
  let(:out) { "backgrounded · a1b2c3d4 · otter ⑂ kit\n" }
  let(:row) { { 'id' => 'o1', 'dom' => 'fig', 'home' => home } }
  let(:locals) { Object.new }
  let(:sorter) { Object.new }

  before do
    @saved = Dude::Transcript::DudeRegistry.instance_variable_get(:@path)
    Dude::Transcript::DudeRegistry.path = roster
    FileUtils.mkdir_p(home)
    File.write(File.join(home, 'CLAUDE.md'), "rules\n")
    File.write(roster, JSON.generate('silos' => { 'otter' => row }))
    FileUtils.mkdir_p(File.dirname(job))
    File.write(job, JSON.generate('sessionId' => 'k9'))
    stub(Dir).home { user }
    stub(Dude::Dudes::FreshJobs).ids { ['a1b2c3d4'] }
    stub(Dude::Dudes::FreshJobs).new(anything, anything) { jobs }
    stub(jobs).drop
    stub(Dude::Dudes::StartFolder).of(anything, anything, anything) { user }
    stub(Dude::Local::Resolver).path_of(anything, known: true) { nil }
    stub(Dude::Local::Locals).new(anything, anything) { locals }
    stub(locals).call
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

  after { Dude::Transcript::DudeRegistry.path = @saved }

  it 'starts the fork with the settings of the parent CLAUDE.md' do
    expect(sut.call).to be true
  end
end
