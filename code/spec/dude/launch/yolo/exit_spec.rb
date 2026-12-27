require_relative '../../../spec_helper'
require 'dude/launch/yolo'

describe Dude::Launch::Yolo, 'resume and exit' do
  include RR::DSL

  let(:env) { { 'SHELL' => '/usr/bin/fish' } }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:sh) { Object.new }
  let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }
  let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
  let(:continue) { 'u have been restarted continue if needed' }
  let(:resume) { ['claude', '--dangerously-skip-permissions', '-c', continue] }
  let(:sut) { described_class.new(env: env, files: files, dirs: dirs, sh: sh) }

  before do
    mock(dirs).mktmpdir('dude') { |&block| block ? block.call('/t') : '/t' }
    mock(files).join('/t', 'restart') { '/t/restart' }
  end

  def exit_status
    sut.run
    0
  rescue SystemExit => e
    e.status
  end

  context 'when claude starts' do
    before { mock(sh).system(flag, *agents) { true } }

    context 'when the flag is left once' do
      before do
        mock(files).file?('/t/restart') { true }.ordered
        mock(files).delete('/t/restart').ordered
        mock(sh).system(flag, *resume) { true }.ordered
        mock(files).file?('/t/restart') { false }.ordered
      end

      it('resumes with no shell when SHELL is fish') do
        expect(exit_status).to eq 0
      end
    end

    context 'when a resumed run leaves the flag' do
      before do
        mock(files).file?('/t/restart') { true }.ordered
        mock(files).delete('/t/restart').ordered
        mock(sh).system(flag, *resume) { true }.ordered
        mock(files).file?('/t/restart') { true }.ordered
        mock(files).delete('/t/restart').ordered
        mock(sh).system(flag, *resume) { true }.ordered
        mock(files).file?('/t/restart') { false }.ordered
      end

      it('resumes again while a resumed run leaves the flag') do
        expect(exit_status).to eq 0
      end
    end

    context 'when the restart fails' do
      before do
        mock(Dude::Launch::ExitCode).of(anything) { 3 }
        mock(files).file?('/t/restart') { true }.ordered
        mock(files).delete('/t/restart').ordered
        mock(sh).system(flag, *resume) { false }.ordered
        mock(files).file?('/t/restart') { false }.ordered
      end

      it('exits with the status of a restart that fails') do
        expect(exit_status).to eq 3
      end
    end

    context 'when claude ends with 0' do
      before { mock(files).file?('/t/restart') { false } }

      it('exits with 0 when claude ends with 0') do
        expect(exit_status).to eq 0
      end
    end
  end

  context 'when claude cannot start' do
    before { mock(sh).system(flag, *agents) { nil } }

    it('prints a line when claude cannot start') do
      expect { exit_status }.to output("command not found: claude\n").to_stderr
    end

    it('exits 127 when claude cannot start') do
      expect(exit_status).to eq 127
    end
  end

  context 'when claude fails' do
    before do
      mock(Dude::Launch::ExitCode).of(anything) { 3 }
      mock(sh).system(flag, *agents) { false }
    end

    context 'when no restart is asked' do
      before { mock(files).file?('/t/restart') { false } }

      it('prints no line when claude fails') do
        expect { exit_status }.not_to output.to_stderr
      end

      it('exits with the status of claude when claude fails') do
        expect(exit_status).to eq 3
      end
    end

    context 'when the restart runs' do
      before do
        mock(files).file?('/t/restart') { true }.ordered
        mock(files).delete('/t/restart').ordered
        mock(sh).system(flag, *resume) { true }.ordered
        mock(files).file?('/t/restart') { false }.ordered
      end

      it('restarts after an error and exits with the status of the last run') do
        expect(exit_status).to eq 0
      end
    end
  end

  context 'when claude is killed' do
    before do
      mock(Dude::Launch::ExitCode).of(anything) { 143 }
      mock(sh).system(flag, *agents) { false }
      mock(files).file?('/t/restart') { false }
    end

    it('exits with the code that ExitCode gives when claude is killed') do
      expect(exit_status).to eq 143
    end
  end
end
