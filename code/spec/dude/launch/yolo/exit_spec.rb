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
  let(:folder) { {} }

  before do
    mock(dirs).mktmpdir('dude') { |&block| in_folder { block.call('/t') } }
    mock(files).join('/t', 'restart') { '/t/restart' }
    stub(files).file?('/t/restart') { flags.shift }
  end

  def exit_status
    sut.run
    0
  rescue SystemExit => e
    e.status
  end

  def in_folder
    folder[:open] = true
    yield
  ensure
    folder[:open] = false
  end

  context 'when claude runs inside the private folder' do
    let(:flags) { [false] }

    before do
      stub(Dude::Launch::ExitCode).of(anything) { 3 }
      mock(sh).system(anything, *agents) { folder[:open] }
    end

    it('runs claude inside the private folder that mktmpdir removes') do
      expect(exit_status).to eq 0
    end
  end

  context 'when a resumed run runs inside the private folder' do
    before do
      stub(Dude::Launch::ExitCode).of(anything) { 3 }
      mock(sh).system(anything, *agents) { true }
      mock(files).delete('/t/restart')
      mock(sh).system(anything, *resume) { folder[:open] }
    end

    it('resumes inside the private folder that mktmpdir removes') do
      expect(exit_status).to eq 0
    end
  end

  context 'when claude cannot start inside the private folder' do
    before { mock(sh).system(anything, *agents) { folder[:open] ? nil : true } }

    it('starts claude inside the private folder before it fails') do
      expect(exit_status).to eq 127
    end
  end

  context 'when claude starts' do
    before { mock(sh).system(anything, *agents) { true } }

    context 'when the flag is left once' do
      before do
        mock(files).delete('/t/restart')
        mock(sh).system(anything, *resume) { true }
      end

      it('resumes with no shell when SHELL is fish') do
        expect(exit_status).to eq 0
      end
    end

    context 'when a resumed run leaves the flag' do
      let(:flags) { [true, true, false] }

      before do
        mock(files).delete('/t/restart').times(2)
        mock(sh).system(anything, *resume) { true }.times(2)
      end

      it('resumes again while a resumed run leaves the flag') do
        expect(exit_status).to eq 0
      end
    end

    context 'when the restart fails' do
      before do
        mock(Dude::Launch::ExitCode).of(anything) { 3 }
        mock(files).delete('/t/restart')
        mock(sh).system(anything, *resume) { false }
      end

      it('exits with the status of a restart that fails') do
        expect(exit_status).to eq 3
      end
    end
  end

  context 'when claude cannot start' do
    before { mock(sh).system(anything, *agents) { nil } }

    it('prints a line when claude cannot start') do
      expect { exit_status }.to output("command not found: claude\n").to_stderr
    end

    it('exits 127 when claude cannot start') { expect(exit_status).to eq 127 }
  end

  context 'when claude fails' do
    before do
      mock(Dude::Launch::ExitCode).of(anything) { 3 }
      mock(sh).system(anything, *agents) { false }
    end

    context 'when no restart is asked' do
      let(:flags) { [false] }

      it('prints no line when claude fails') do
        expect { exit_status }.not_to output.to_stderr
      end
    end

    context 'when the restart runs' do
      before do
        mock(files).delete('/t/restart')
        mock(sh).system(anything, *resume) { true }
      end

      it('restarts after an error and exits with the status of the last run') do
        expect(exit_status).to eq 0
      end
    end
  end
end
