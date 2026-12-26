require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/fork_creation'

describe Dude::Dudes::ForkCreation do
  include RR::DSL

  let(:dude) { Object.new }
  let(:dom) { 'fig' }
  let(:sut) { described_class.new(dude, 'kit', registry) }
  let(:registry) { Object.new }
  let(:fresh_registry) { Object.new }
  let(:fork_start) { ['otter ⑂ kit', '/fixture/fig', dude, fresh_registry] }
  let(:first_row) { { 'dom' => 'fig', 'parent' => 'otter', 'fork' => 'kit' } }
  let(:no_dom_row) { { 'parent' => 'otter', 'fork' => 'kit' } }
  let(:fork_row) do
    { 'dom' => 'fig', 'parent' => 'otter', 'fork' => 'kit', 'id' => 'k9' }
  end
  let(:order) do
    [
      [:add, 'silos', 'otter ⑂ kit', first_row], [:registry], [:start],
      [:add, 'silos', 'otter ⑂ kit', fork_row]
    ]
  end
  let(:made) { "made: otter ⑂ kit\n" }
  let(:no_room) { "failed: otter ⑂ kit: no room\n" }
  let(:no_transcript) { "failed: otter ⑂ kit: no transcript for otter ⑂ kit\n" }
  let(:no_own) { "failed: otter ⑂ kit: otter ⑂ kit got no own session\n" }
  let(:interrupted) { "failed: interrupted\n" }
  let(:writer) { Object.new }
  let(:start) { Object.new }
  let(:waiter) { Object.new }
  let(:jobs) { Object.new }
  let(:sorter) { Object.new }
  let(:local_path) { nil }
  let(:transcript) { true }
  let(:calls) { [] }

  before do
    stub(dude).name { 'otter' }
    stub(dude).id { 'o1' }
    stub(dude).dom { dom }
    stub(Dude::Dudes::ResumeFlags).default_registry do
      calls << [:registry]
      fresh_registry
    end
    stub(Dude::Dudes::FreshJobs).ids { ['job0'] }
    stub(Dude::Dudes::FreshJobs).new('otter ⑂ kit', ['job0']) { jobs }
    stub(jobs).drop
    stub(Dude::Dudes::StartFolder).of('otter', dom, registry) do
      '/fixture/fig'
    end
    stub(Dude::Local::Resolver).path_of(anything, known: true) { local_path }
    stub(Dude::Dudes::Roster).new { writer }
    stub(writer).add { |*args| calls << [:add, *args] }
    stub(writer).drop('silos', 'otter ⑂ kit')
    stub(Dude::Dudes::ForkStart).new(*fork_start) { start }
    stub(start).call do
      calls << [:start]
      'k9'
    end
    stub(Dude::Dudes::TranscriptWait).new('k9') { waiter }
    stub(waiter).call { transcript }
    stub(Dude::Dudes::Paint).job_of('o1') { nil }
    stub(Dude::Dom::Sort).new(dom) { sorter }
    stub(sorter).call
    stub(Dude::Dudes::Hush).run { |&block| block.call }
    stub(Dude::Dudes::Hush).quiet
    stub(Dude::Dudes::Hush).each { |items, &block| items.each(&block) }
  end

  describe '#call' do
    it 'prints that the fork is made' do
      expect { sut.call }.to output(made).to_stdout
    end

    it 'adds the first row, reads the registry, then starts the fork' do
      mock(Dude::Dudes::ForkStart).new(*fork_start) { start }
      expect { sut.call }.to output(made).to_stdout
      expect(calls).to eq(order)
    end

    it 'writes the first row with no id' do
      mock(writer).add('silos', 'otter ⑂ kit', first_row)
      expect { sut.call }.to output(made).to_stdout
    end

    it 'adds the row again with the id of the fork' do
      mock(writer).add('silos', 'otter ⑂ kit', fork_row)
      expect { sut.call }.to output(made).to_stdout
    end

    it 'sorts the fork in the dom of its parent' do
      mock(Dude::Dom::Sort).new('fig') { sorter }
      mock(sorter).call
      expect { expect(sut.call).to be true }.not_to output.to_stderr
    end

    context 'when the parent has a color' do
      let(:paint) { Object.new }

      before do
        stub(Dude::Dudes::Paint).job_of('o1') { { color: 'blue' } }
      end

      it 'paints the fork in the color of the parent' do
        mock(Dude::Dudes::Paint).new('k9', 'blue') { paint }
        mock(paint).call
        expect { sut.call }.to output(made).to_stdout
      end
    end

    context 'when the parent has no dom' do
      let(:dom) { nil }

      it 'does not sort and still makes the fork' do
        dont_allow(Dude::Dom::Sort).new
        expect { sut.call }.to output(made).to_stdout
      end

      it 'writes the first row with no dom key' do
        mock(writer).add('silos', 'otter ⑂ kit', no_dom_row)
        expect { sut.call }.to output(made).to_stdout
      end
    end

    context 'when the start fails' do
      before do
        stub(start).call { raise Dude::Dudes::Claude::Failed, 'no room' }
      end

      it 'prints the failed line to stderr and returns false' do
        expect { expect(sut.call).to be false }.to output(no_room).to_stderr
      end

      it 'drops the row and the job' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        mock(jobs).drop
        expect { sut.call }.to output(no_room).to_stderr
      end
    end

    context 'when the transcript does not come in time' do
      let(:transcript) { false }

      it 'drops the row and the job' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        mock(jobs).drop
        expect { sut.call }.to output(no_transcript).to_stderr
      end
    end

    context 'when the session is the one of the parent' do
      before { stub(start).call { 'o1' } }

      it 'drops the row and the job' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        mock(jobs).drop
        expect { sut.call }.to output(no_own).to_stderr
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
        expect { sut.call }.to output(no_room).to_stderr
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
        expect { sut.call }.to output(no_room).to_stderr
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
      let(:exit_error) do
        sut.call
        nil
      rescue SystemExit => error
        error
      end

      before { stub(start).call { raise Interrupt } }

      it 'prints that it was interrupted' do
        expect { exit_error }.to output(interrupted).to_stderr
      end

      it 'exits 1' do
        expect { expect(exit_error.status).to eq(1) }
          .to output(interrupted).to_stderr.and output('').to_stdout
      end

      it 'drops the row' do
        mock(writer).drop('silos', 'otter ⑂ kit')
        expect { sut.call }.to raise_error(SystemExit)
      end
    end
  end
end
