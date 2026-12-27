require_relative '../../../spec_helper'
require 'dude/launch/yolo'

describe Dude::Launch::Yolo, 'resume and exit' do
  include RR::DSL

  let(:env) { { 'SHELL' => '/usr/bin/fish' } }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:sh) { Object.new }
  let(:flags) { [true, false] }
  let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
  let(:continue) { 'u have been restarted continue if needed' }
  let(:resume) { ['claude', '--dangerously-skip-permissions', '-c', continue] }
  let(:sut) { described_class.new(env: env, files: files, dirs: dirs, sh: sh) }

  before do
    mock(dirs).mktmpdir('dude') { |&block| block.call('/t') }
    mock(files).join('/t', 'restart') { '/t/restart' }
    stub(files).file?('/t/restart') { flags.shift }
  end

  context 'when claude starts' do
    before { mock(sh).system(anything, *agents) { true } }

    context 'when the flag is left once' do
      before do
        mock(files).delete('/t/restart')
        mock(sh).system(anything, *resume) { true }
      end

      it('resumes with no shell when SHELL is fish') { sut.run }
    end

    context 'when a resumed run leaves the flag' do
      let(:flags) { [true, true, false] }

      before do
        mock(files).delete('/t/restart').times(2)
        mock(sh).system(anything, *resume) { true }.times(2)
      end

      it('resumes again while a resumed run leaves the flag') { sut.run }
    end

    context 'when the restart fails' do
      before do
        mock(Dude::Launch::ExitCode).of(anything) { 3 }
        mock(files).delete('/t/restart')
        mock(sh).system(anything, *resume) { false }
      end

      it('exits with the status of a restart that fails') do
        expect { sut.run }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq 3
        end
      end
    end
  end

  context 'when claude cannot start' do
    before { mock(sh).system(anything, *agents) { nil } }

    it('prints a line when claude cannot start') do
      expect { expect { sut.run }.to raise_error(SystemExit) }
        .to output("command not found: claude\n").to_stderr
    end

    it('exits 127 when claude cannot start') do
      expect { sut.run }.to raise_error(SystemExit) do |error|
        expect(error.status).to eq 127
      end
    end
  end

  context 'when claude fails' do
    before do
      mock(Dude::Launch::ExitCode).of(anything) { 3 }
      mock(sh).system(anything, *agents) { false }
    end

    context 'when no restart is asked' do
      let(:flags) { [false] }

      it('prints no line when claude fails') do
        expect { expect { sut.run }.to raise_error(SystemExit) }
          .not_to output.to_stderr
      end
    end

    context 'when the restart runs' do
      before do
        mock(files).delete('/t/restart')
        mock(sh).system(anything, *resume) { true }
      end

      it('restarts after an error and exits with the status of the last run') do
        expect { sut.run }.not_to raise_error
      end
    end
  end
end
