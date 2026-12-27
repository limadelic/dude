require_relative '../../../spec_helper'
require 'dude/launch/yolo'

describe Dude::Launch::Yolo, 'resume and exit' do
  include RR::DSL

  let(:env) { { 'SHELL' => '/usr/bin/fish' } }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:sh) { double }
  let(:flags) { [true, false] }
  let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
  let(:resume) { %w[claude --dangerously-skip-permissions -c] + ['u have been restarted continue if needed'] }
  let(:sut) { described_class.new(env: env, files: files, dirs: dirs, sh: sh) }

  before do
    mock(dirs).mktmpdir('dude') { |&block| block.call('/t') }
    mock(files).join('/t', 'restart') { '/t/restart' }
    stub(files).file?('/t/restart') { flags.shift }
  end

  it('resumes with no shell when SHELL is fish') do
    mock(sh).system(anything, *agents) { true }
    mock(files).delete('/t/restart')
    mock(sh).system(anything, *resume) { true }
    sut.run
  end

  it('resumes again while a resumed run leaves the flag') do
    flags.replace([true, true, false])
    mock(sh).system(anything, *agents) { true }
    mock(files).delete('/t/restart').times(2)
    mock(sh).system(anything, *resume) { true }.times(2)
    sut.run
  end

  it('prints a line when claude cannot start') do
    mock(sh).system(anything, *agents) { nil }
    expect { expect { sut.run }.to raise_error(SystemExit) }.to output("command not found: claude\n").to_stderr
  end

  it('exits 127 when claude cannot start') do
    mock(sh).system(anything, *agents) { nil }
    expect { sut.run }.to raise_error(SystemExit) { |error| expect(error.status).to eq 127 }
  end
  it('exits with the status of a restart that fails') { mock(Dude::Launch::ExitCode).of(anything) { 3 }; mock(sh).system(anything, *agents) { true }; mock(files).delete('/t/restart'); mock(sh).system(anything, *resume) { false }; expect { sut.run }.to raise_error(SystemExit) { |error| expect(error.status).to eq 3 } }
  it('restarts after an error and exits with the status of the last run') { mock(Dude::Launch::ExitCode).of(anything) { 3 }; mock(sh).system(anything, *agents) { false }; mock(files).delete('/t/restart'); mock(sh).system(anything, *resume) { true }; expect { sut.run }.not_to raise_error }
  it('prints no line when claude fails') { flags.replace([false]); mock(Dude::Launch::ExitCode).of(anything) { 3 }; mock(sh).system(anything, *agents) { false }; expect { expect { sut.run }.to raise_error(SystemExit) }.not_to output.to_stderr }
end
