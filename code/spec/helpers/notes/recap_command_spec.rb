require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/cli'
require 'fileutils'
require 'json'
require 'tmpdir'

describe Dude::Helpers::Notes::RecapCommand do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:usage) do
    'dude recap  # Before a compact, save what you typed in the local ' \
      "(dude hooks on runs it)\n"
  end

  before { stub(STDIN).tty? { false } }

  it 'prints the usage line and exits 1 for a stray word' do
    expect_abort(usage) do
      sut.line('donny')
    end
  end

  context 'when stdin is a terminal' do
    before do
      stub(STDIN).tty? { true }
      stub(STDIN).read { raise Exception, 'stdin was read' }
    end

    it 'prints the usage line and exits 1 for dude recap' do
      expect_abort(usage) do
        described_class.start([])
      end
    end

    it 'prints the usage line and exits 1 for dude recap line' do
      expect_abort(usage) do
        described_class.start(['line'])
      end
    end

    it 'prints nothing and exits 0 for dude recap guard' do
      expect { described_class.start(['guard']) }
        .not_to output.to_stdout_from_any_process
    end
  end

  context 'when stdin is a pipe' do
    it 'still reads the pipe' do
      stub(STDIN).tty? { false }
      expect(STDIN).to receive(:read).and_return('')

      sut.line
    end

    it 'prints the local of the session it reads' do
      stub(STDIN).tty? { false }
      stub(STDIN).read { '{"session_id":"sid","cwd":"/fixture/silo"}' }
      stub(Dir).home { '/fixture' }
      stub(File).directory?('/fixture/silo') { true }
      line = Object.new
      stub(line).call { 'Your local: /fixture/silo/CLAUDE.local.md.' }
      stub(Dude::Local::Recap::Line).new(anything, anything) { line }

      expect { sut.line }
        .to output("Your local: /fixture/silo/CLAUDE.local.md.\n").to_stdout
    end
  end

  def with_home(files, &block)
    Dir.mktmpdir { |home| stage(home, files, &block) }
  end

  def stage(home, files, &block)
    stub(Dir).home { home }
    stub(STDIN).read { JSON.generate('session_id' => 'sid', 'cwd' => home) }
    files.each { |path, text| write(File.join(home, path), text) }
    block.call
  end

  def write(path, text)
    FileUtils.mkdir_p(text ? File.dirname(path) : path)
    File.write(path, text) if text
  end

  context 'with broken local files' do
    [
      ['the job state is an array', { '.claude/jobs/sid/state.json' => '[]' }],
      ['a session file is an array', { '.claude/sessions/1.json' => '[1]' }],
      ['a session entry is a directory', { '.claude/sessions/x.json' => nil }],
      [
        'a local row names a missing user',
        {
          '.claude/sessions/1.json' => '{"sessionId":"sid","name":"x"}',
          'CLAUDE.local.md' => "# Locals\n\n- x: ~nosuchuser/y.md\n"
        }
      ]
    ].each do |label, files|
      context "when #{label}" do
        it 'prints nothing' do
          with_home(files) { expect { sut.line }.not_to output.to_stdout }
        end

        it 'allows the call' do
          with_home(files) { expect { sut.guard }.not_to raise_error }
        end
      end
    end
  end

  context 'with a local row that names a missing user' do
    let(:files) do
      {
        '.claude/sessions/1.json' => '{"sessionId":"sid","name":"silo"}',
        'CLAUDE.local.md' => "# Locals\n\n- silo: ~nosuchuser/y.md\n"
      }
    end

    def guard_status(tool_name, tool_input)
      with_home(files) { run_guard(tool_name, tool_input) }
      0
    rescue SystemExit => error
      error.status
    end

    def run_guard(tool_name, tool_input)
      data = { 'session_id' => 'sid', 'cwd' => Dir.home }
      data.merge!('tool_name' => tool_name, 'tool_input' => tool_input)
      stub(STDIN).read { JSON.generate(data) }
      sut.guard
    end

    it 'blocks a write to a local with status 2' do
      expect(guard_status('Write', 'file_path' => 'CLAUDE.local.md')).to eq(2)
    end

    it 'warns that the local cannot be resolved' do
      expect { guard_status('Write', 'file_path' => 'CLAUDE.local.md') }
        .to output(/\ABlocked: cannot resolve your local: /).to_stderr
    end

    it 'allows a tool call that has no local with status 0' do
      expect(guard_status('Bash', 'command' => 'ls')).to eq(0)
    end

    it 'prints nothing for a tool call that has no local' do
      expect { guard_status('Bash', 'command' => 'ls') }.not_to output.to_stderr
    end
  end

  context 'with the local stack stubbed' do
    let(:line) { Object.new }
    let(:guard) { Object.new }
    let(:local) { 'Your local: /fixture/silo/CLAUDE.local.md.' }
    let(:stdin) { '{"session_id":"sid","cwd":"/fixture/silo"}' }

    before do
      stub(STDIN).read { stdin }
      stub(Dir).home { '/fixture' }
      stub(File).directory?('/fixture/silo') { true }
      stub(Dude::Local::Recap::Line).new(anything, anything) { line }
      stub(line).call { local }
      stub(Dude::Local::Gate::Guard).new(anything, '/fixture/.claude') { guard }
    end

    describe '#line' do
      it 'prints the line for this session' do
        expect { sut.line }.to output("#{local}\n").to_stdout
      end

      context 'when the input is not usable' do
        let(:stdin) { '' }

        it 'prints nothing' do
          expect { sut.line }.not_to output.to_stdout
        end
      end

      context 'when the work raises' do
        before { stub(line).call { raise 'boom' } }

        it 'prints nothing' do
          expect { sut.line }.not_to output.to_stdout
        end

        it 'exits 0' do
          expect { sut.line }.not_to raise_error
        end
      end
    end

    describe '#guard' do
      it 'allows the tool call when there is no refusal' do
        stub(guard).refusal { nil }

        expect { sut.guard }.not_to output.to_stderr
      end

      context 'when there is a refusal' do
        before do
          stub(guard).refusal { 'Blocked: nope' }
          stub(sut).warn(anything)
        end

        it 'exits with status 2' do
          expect { sut.guard }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(2)
          end
        end

        it 'warns the refusal' do
          stub(sut).warn('Blocked: nope')

          expect { sut.guard }.to raise_error(SystemExit)
        end
      end

      [
        ['empty input', ''],
        ['bad JSON', '{"cwd":'],
        ['a JSON array', '[]'],
        ['a JSON string', '"/fixture/silo"'],
        ['no cwd', '{"session_id":"sid"}'],
        ['a cwd that is not a string', '{"cwd":5}']
      ].each do |label, input|
        context "when the input is #{label}" do
          let(:stdin) { input }

          it 'exits without a refusal' do
            expect { sut.guard }.not_to raise_error
          end

          it 'prints nothing' do
            expect { sut.guard }.not_to output.to_stderr
          end
        end
      end

      context 'when the cwd does not exist' do
        let(:stdin) { '{"cwd":"/fixture/gone"}' }

        before { stub(File).directory?('/fixture/gone') { false } }

        it 'exits without a refusal' do
          expect { sut.guard }.not_to raise_error
        end
      end
    end
  end

  context 'when the hook source starts a new context' do
    let(:status) do
      { 'base' => { 'sid' => 80, 'other' => 20 }, 'color' => 'red' }
    end

    let(:saves) { [] }

    before do
      stub(Dude::StatusLine::StatusFile).load(anything) { status.dup }
      stub(Dude::StatusLine::StatusFile)
        .save(anything, anything) { |_dir, saved| saves << saved }
    end

    def run_source(source)
      with_home({}) do
        stub(STDIN).read { JSON.generate(hook_input(source)) }
        sut.line
      end
    end

    def hook_input(source)
      { 'session_id' => 'sid', 'cwd' => Dir.home, 'source' => source }
    end

    context 'when the source is compact' do
      it 'removes the base and keeps the color' do
        mock(Dude::StatusLine::StatusFile)
          .save(anything, { 'base' => { 'other' => 20 }, 'color' => 'red' })
        run_source('compact')
      end
    end

    context 'when the source is compact and there is no status file' do
      let(:status) { {} }

      it 'writes no status file' do
        run_source('compact')
        expect(saves).to be_empty
      end
    end

    %w[startup clear].each do |source|
      context "when the source is #{source}" do
        it 'removes the base and keeps the color' do
          mock(Dude::StatusLine::StatusFile)
            .save(anything, { 'base' => { 'other' => 20 }, 'color' => 'red' })
          run_source(source)
        end
      end
    end

    context 'when the source is resume' do
      it 'keeps the base' do
        run_source('resume')
        expect(saves).to be_empty
      end
    end
  end
end
