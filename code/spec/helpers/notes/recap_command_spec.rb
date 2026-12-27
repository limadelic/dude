require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/cli'

describe Dude::Helpers::Notes::RecapCommand do
  include RR::DSL

  let(:home) { '/fixture' }
  let(:stdin) { Object.new }
  let(:sut) { described_class.new(home:, stdin:) }
  let(:line) { Object.new }
  let(:guard) { Object.new }
  let(:block) { Object.new }
  let(:file) { Dude::StatusLine::StatusFile }
  let(:gate) { Dude::Local::Gate::Guard }
  let(:recap) { Dude::Local::Recap::Line }
  let(:local) { 'Your local: /fixture/silo/CLAUDE.local.md.' }
  let(:refusal) { nil }
  let(:source) { 'compact' }
  let(:input) { JSON.generate('session_id' => 'sid', 'cwd' => '/') }
  let(:usage) do
    'dude recap  # Before a compact, save what you typed in the local ' \
      "(dude hooks on runs it)\n"
  end

  subject(:run) { sut.line }

  before { stub(stdin).tty? { false } }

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

    context 'for dude recap guard' do
      subject(:run) { cli(['guard']) }

      it('prints nothing') { expect { run }.not_to output.to_stdout }
    end
  end

  context 'when it reads the pipe' do
    before { mock(stdin).read { '' } }

    it('reads the pipe') { run }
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
          stub(Dude::Local::Block).new(anything, anything) { raise error }
          stub(gate).new(anything, anything) { raise error }
        end

        it('prints nothing') { expect { run }.not_to output.to_stdout }
        it('allows the call') { expect { sut.guard }.not_to raise_error }
      end
    end
  end

  context 'with a local row that names a missing user' do
    let(:cannot) do
      "Blocked: cannot resolve your local: user nosuchuser doesn't exist"
    end

    let(:warned) { "#{cannot}\n" }

    before do
      stub(stdin).read { input }
      stub(gate).new(anything, '/fixture/.claude') { guard }
      stub(guard).refusal { cannot }
    end

    subject(:run) { sut.guard }
    subject(:status) { exit_status { run } }

    it('blocks a write with status 2') { expect(status).to eq(2) }
    it('warns that the local cannot be resolved') do
      expect { status }.to output(warned).to_stderr
    end
  end

  context 'with a tool call that has no local' do
    before do
      stub(stdin).read { input }
      stub(gate).new(anything, '/fixture/.claude') { guard }
      stub(guard).refusal { nil }
    end

    subject(:run) { sut.guard }
    subject(:status) { exit_status { run } }

    it('allows the call with status 0') { expect(status).to eq(0) }
    it('prints nothing') { expect { run }.not_to output.to_stderr }
  end

  context 'with the local stack stubbed' do
    before do
      stub(stdin).read { input }
      stub(recap).new(anything, anything) { line }
      stub(gate).new(anything, '/fixture/.claude') { guard }
      stub(guard).refusal { refusal }
    end

    context 'when the line is built' do
      before { stub(line).call { local } }

      it('prints the line for this session') do
        expect { run }.to output("#{local}\n").to_stdout
      end
    end

    context 'when the input is not usable' do
      let(:input) { '' }

      it('prints nothing') { expect { run }.not_to output.to_stdout }
    end

    context 'when the work raises' do
      before { stub(line).call { raise 'boom' } }

      it('prints nothing') { expect { run }.not_to output.to_stdout }
      it('exits 0') { expect { run }.not_to raise_error }
    end

    context 'when the guard allows the tool call' do
      subject(:run) { sut.guard }

      it('prints nothing') { expect { run }.not_to output.to_stderr }
    end

    context 'when the guard refuses the tool call' do
      subject(:run) { sut.guard }
      subject(:status) { exit_status { run } }
      let(:refusal) { 'Blocked: nope' }
      let(:warned) { "#{refusal}\n" }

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

        it('exits without a refusal') { expect { run }.not_to raise_error }
        it('prints nothing') { expect { run }.not_to output.to_stderr }
      end
    end
  end

  context 'when the hook source starts a new context' do
    let(:status) do
      { 'base' => { 'sid' => 80, 'other' => 20 }, 'color' => 'red' }
    end

    let(:kept) { { 'base' => { 'other' => 20 }, 'color' => 'red' } }
    let(:data) { { 'session_id' => 'sid', 'cwd' => '/', 'source' => source } }
    let(:input) { JSON.generate(data) }

    before do
      stub(stdin).read { input }
      stub(file).load(anything) { status.dup }
      stub(Dude::Local::Block).new(anything, anything) { block }
      stub(block).header { nil }
    end

    context 'when the source is compact' do
      before { mock(file).save(anything, kept) }

      it('removes the base and keeps the color') { run }
    end

    context 'when the source is compact and there is no status file' do
      let(:status) { {} }

      before { dont_allow(file).save }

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

      before { dont_allow(file).save }

      it('keeps the base') { run }
    end
  end
end
