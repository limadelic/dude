require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'
require 'fileutils'
require 'json'
require 'tmpdir'

describe Dude::Helpers::LocalCommand do
  include RR::DSL

  let(:sut) { described_class.new }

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
          'CLAUDE.local.md' => "# Locals\n\n- x: ~nosuchuser/y\n"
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

  context 'with the local stack stubbed' do
    let(:line) { Object.new }
    let(:guard) { Object.new }
    let(:local) { 'Your local: /fixture/silo/CLAUDE.local.md.' }
    let(:stdin) { '{"session_id":"sid","cwd":"/fixture/silo"}' }

    before do
      stub(STDIN).read { stdin }
      stub(Dir).home { '/fixture' }
      stub(File).directory?('/fixture/silo') { true }
      stub(Dude::Local::Line).new(anything, '/fixture/.claude') { line }
      stub(line).call { local }
      stub(Dude::Local::Guard).new(anything, '/fixture/.claude') { guard }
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
end
