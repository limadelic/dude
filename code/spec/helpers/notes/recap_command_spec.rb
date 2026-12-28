require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/cli'

describe Dude::Helpers::Notes::RecapCommand do
  include RR::DSL

  let(:home) { '/fixture' }
  let(:stdin) { Object.new }
  let(:sut) { described_class.new(home:, stdin:) }
  let(:tty) { false }
  let(:line) { Object.new }
  let(:guard) { Object.new }
  let(:block) { Object.new }
  let(:block_class) { Dude::Local::Block }
  let(:recap) { Dude::Local::Recap::Line }
  let(:gate) { Dude::Local::Gate::Guard }
  let(:file) { Dude::StatusLine::StatusFile }
  let(:local) { 'Your local: /fixture/silo/CLAUDE.local.md.' }
  let(:shown) { "#{local}\n" }
  let(:data) { { 'session_id' => 'sid', 'cwd' => '/' } }
  let(:input) { JSON.generate(data) }
  let(:refusal) { 'Blocked: nope' }
  let(:usage) do
    'dude recap  # Before a compact, save what you typed in the local ' \
      "(dude hooks on runs it)\n"
  end

  subject(:run) { sut.line }

  before { stub(stdin).tty? { tty } }

  def cli(argv) = described_class.start(argv)

  def exit_status
    yield
    0
  rescue SystemExit => error
    error.status
  end

  it('usage for a stray word') { expect_abort(usage) { sut.line('donny') } }

  context 'when stdin is a terminal' do
    before do
      stub(STDIN).tty? { true }
      dont_allow(STDIN).read
    end

    it('usage for dude recap') { expect_abort(usage) { cli([]) } }
    it('usage for dude recap line') { expect_abort(usage) { cli(['line']) } }
  end

  context 'when the guard runs on a terminal' do
    let(:tty) { true }
    subject(:run) { sut.guard }
    subject(:status) { exit_status { run } }

    before do
      stub(stdin).read { input }
      stub(gate).new(anything, anything) { guard }
      stub(guard).refusal { refusal }
    end

    it('does not block') { expect(status).to eq(0) }
    it('prints nothing') { expect { status }.not_to output.to_stderr }
  end

  context 'when it reads the pipe' do
    before { mock(stdin).read { '' } }

    it('reads the pipe') { run }
  end

  context 'when the pipe cannot be read' do
    before { stub(stdin).read { raise IOError } }

    it('gives nil when the pipe cannot be read') { expect(run).to eq nil }
  end

  context 'with broken local files' do
    [
      ['the job state is an array', TypeError],
      ['a session file is an array', TypeError],
      ['a session entry is a directory', Errno::EISDIR],
      ['a local row names a missing user', ArgumentError]
    ].each do |label, error|
      context "when #{label}" do
        before do
          stub(stdin).read { input }
          stub(block_class).new(anything, anything) { raise error }
          stub(gate).new(anything, anything) { raise error }
        end

        it('prints nothing') { expect { run }.not_to output.to_stdout }
        it('allows the call') { expect(exit_status { sut.guard }).to eq(0) }
      end
    end
  end

  context 'with a local row that names a missing user' do
    let(:cannot) do
      "Blocked: cannot resolve your local: user nosuchuser doesn't exist"
    end

    let(:warned) { "#{cannot}\n" }

    subject(:run) { sut.guard }
    subject(:status) { exit_status { run } }

    before do
      stub(stdin).read { input }
      mock(gate).new(data, '/fixture/.claude') { guard }
      stub(guard).refusal { cannot }
    end

    it('blocks a write with status 2') { expect(status).to eq(2) }
    it('warns the refusal') { expect { status }.to output(warned).to_stderr }
  end

  context 'with a tool call that has no local' do
    subject(:run) { sut.guard }
    subject(:status) { exit_status { run } }

    before do
      stub(stdin).read { input }
      mock(gate).new(data, '/fixture/.claude') { guard }
      stub(guard).refusal { nil }
    end

    it('allows the call with status 0') { expect(status).to eq(0) }
    it('prints nothing') { expect { status }.not_to output.to_stderr }
  end

  context 'with the local stack stubbed' do
    let(:seat_class) { Dude::Local::Recap::Seat }
    let(:seat) { Object.new }

    before do
      stub(stdin).read { input }
      stub(seat_class).new(anything, claude: anything) { seat }
    end

    context 'when the line is built' do
      before do
        mock(block_class).new(data, '/fixture/.claude') { block }
        mock(recap).new(data, block) { line }
        stub(line).call { local }
        mock(seat_class).new('sid', claude: '/fixture/.claude') { seat }
        mock(seat).call
      end

      it('prints the line') { expect { run }.to output(shown).to_stdout }
    end

    context 'when there is no line' do
      before do
        stub(block_class).new(anything, anything) { block }
        stub(recap).new(anything, anything) { line }
        stub(line).call { nil }
        stub(seat).call
      end

      it('prints nothing') { expect { run }.not_to output.to_stdout }
    end

    context 'when the cwd is gone' do
      let(:input) { '{"cwd":"/fixture/gone"}' }

      before do
        stub(block_class).new(anything, anything) { block }
        stub(recap).new(anything, anything) { line }
        stub(line).call { local }
      end

      it('prints nothing') { expect { run }.not_to output.to_stdout }
    end

    context 'when the work raises' do
      before do
        stub(block_class).new(anything, anything) { block }
        stub(recap).new(anything, anything) { line }
        stub(line).call { raise 'boom' }
      end

      it('prints nothing') { expect { run }.not_to output.to_stdout }
      it('gives nil when the work raises') { expect(run).to eq nil }
    end

    context 'when the guard allows the tool call' do
      subject(:run) { sut.guard }
      subject(:status) { exit_status { run } }

      before do
        mock(gate).new(data, '/fixture/.claude') { guard }
        stub(guard).refusal { nil }
      end

      it('prints nothing') { expect { status }.not_to output.to_stderr }
    end

    context 'when the guard refuses the tool call' do
      subject(:run) { sut.guard }
      subject(:status) { exit_status { run } }
      let(:warned) { "#{refusal}\n" }

      before do
        mock(gate).new(data, '/fixture/.claude') { guard }
        stub(guard).refusal { refusal }
      end

      it('exits with status 2') { expect(status).to eq(2) }
      it('warns the refusal') { expect { status }.to output(warned).to_stderr }
    end

    {
      'empty input' => '',
      'bad JSON' => '{"cwd":',
      'a JSON array' => '[]',
      'a JSON string' => '"/fixture/silo"',
      'no cwd' => '{"session_id":"sid"}',
      'a cwd that is not a string' => '{"cwd":5}',
      'a cwd that does not exist' => '{"cwd":"/fixture/gone"}'
    }.each do |label, text|
      context "when the input is #{label}" do
        let(:input) { text }

        subject(:run) { sut.guard }
        subject(:status) { exit_status { run } }

        before do
          stub(gate).new(anything, anything) { guard }
          stub(guard).refusal { refusal }
        end

        it('exits without a refusal') { expect(status).to eq(0) }
        it('prints nothing') { expect { status }.not_to output.to_stderr }
      end
    end
  end

  context 'with the default home' do
    let(:sut) { described_class.new(stdin:) }

    before do
      stub(stdin).read { input }
      mock(Dir).home { '/fixture' }
      mock(block_class).new(data, '/fixture/.claude') { block }
      mock(recap).new(data, block) { line }
      stub(line).call { local }
    end

    it('uses the user home') { expect { run }.to output(shown).to_stdout }
  end

  context 'with the default stdin' do
    let(:sut) { described_class.new(home:) }

    before do
      stub($stdin).tty? { false }
      mock($stdin).read { input }
      mock(block_class).new(data, '/fixture/.claude') { block }
      mock(recap).new(data, block) { line }
      stub(line).call { local }
    end

    it('reads the pipe') { expect { run }.to output(shown).to_stdout }
  end

  describe '.recap' do
    subject(:run) { described_class.recap(input) }

    context 'with the user home' do
      before do
        mock(Dir).home { '/fixture' }
        mock(block_class).new(data, '/fixture/.claude') { block }
        mock(recap).new(data, block) { line }
        stub(line).call { local }
      end

      it('uses the user home') { expect { run }.to output(shown).to_stdout }
    end

    context 'when the work raises' do
      before do
        stub(block_class).new(anything, anything) { block }
        stub(recap).new(anything, anything) { line }
        stub(line).call { raise 'boom' }
      end

      it('gives nil when the work raises') { expect(run).to eq nil }
    end
  end

  context 'when the hook source starts a new context' do
    subject(:run) { described_class.show(data, '/fixture') }

    let(:stored) do
      { 'base' => { 'sid' => 80, 'other' => 20 }, 'color' => 'red' }
    end

    let(:kept) { { 'base' => { 'other' => 20 }, 'color' => 'red' } }
    let(:source) { 'compact' }
    let(:data) { { 'session_id' => 'sid', 'cwd' => '/', 'source' => source } }

    before do
      stub(stdin).read { input }
      stub(file).load(anything) { stored.dup }
      stub(block_class).new(anything, anything) { block }
      stub(block).header { nil }
    end

    context 'when the source is compact' do
      before { mock(file).save(anything, kept) }

      it('removes the base and keeps the color') { run }
    end

    context 'when the source is compact and there is no status file' do
      let(:stored) { {} }

      before { mock(file).save(anything, anything).never }

      it('writes no status file') { run }
    end

    %w[startup clear].each do |label|
      context "when the source is #{label}" do
        let(:source) { label }

        before { mock(file).save(anything, kept) }

        it('removes the base and keeps the color') { run }
      end
    end

    context 'when the source is resume' do
      let(:source) { 'resume' }

      before { mock(file).save(anything, anything).never }

      it('keeps the base') { run }
    end
  end
end
