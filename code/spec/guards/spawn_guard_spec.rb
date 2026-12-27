require_relative '../spec_helper'
require 'open3'
require 'pty'

describe SpawnGuard do
  it 'raises for a transcript scan before any process starts' do
    expect { Process.spawn('/nowhere/dude', 'transcript', 'scan', out: File::NULL) }
      .to raise_error(SpawnGuardError, /transcript scan/)
  end

  describe 'a harmless spawn' do
    let(:pid) { Process.spawn('true', out: File::NULL, err: File::NULL) }

    after { Process.wait(pid) }

    it 'lets it through with options' do
      expect(pid).to be_positive
    end
  end

  describe 'Process.spawn' do
    it 'refuses claude' do
      expect { Process.spawn('claude') }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses claude by full path' do
      expect { Process.spawn('/nowhere/claude') }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses security after an env hash' do
      expect { Process.spawn({ 'A' => '1' }, 'security') }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses claude as an argv array' do
      expect { Process.spawn(['claude', 'claude']) }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses claude in a shell string' do
      expect { Process.spawn('cd /nowhere && claude agents') }
        .to raise_error(SpawnGuardError)
    end
  end

  describe 'Kernel' do
    it 'refuses spawn of claude' do
      expect { spawn('claude') }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses system of claude' do
      expect { system('claude') }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses system of claude in a shell string' do
      expect { system('cd /nowhere && claude agents') }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses exec of claude by full path' do
      expect { exec('/nowhere/claude') }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses backticks of claude' do
      expect { `claude agents` }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses %x of claude' do
      expect { %x(claude agents) }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses fork' do
      expect { fork { exit! } }
        .to raise_error(SpawnGuardError)
    end
  end

  describe 'Process.fork' do
    it 'refuses fork' do
      expect { Process.fork { exit! } }
        .to raise_error(SpawnGuardError)
    end
  end

  describe 'IO.popen' do
    it 'refuses claude' do
      expect { IO.popen('claude') { nil } }
        .to raise_error(SpawnGuardError)
    end
  end

  describe 'Open3' do
    it 'refuses capture2 of claude' do
      expect { Open3.capture2('claude') }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses capture2e of claude' do
      expect { Open3.capture2e('claude') }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses capture3 of claude' do
      expect { Open3.capture3('claude') }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses popen2 of claude' do
      expect { Open3.popen2('claude') { nil } }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses popen2e of claude' do
      expect { Open3.popen2e('claude') { nil } }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses popen3 of claude' do
      expect { Open3.popen3('claude') { nil } }
        .to raise_error(SpawnGuardError)
    end

    it 'refuses pipeline of claude' do
      expect { Open3.pipeline(%w[claude agents]) }
        .to raise_error(SpawnGuardError)
    end
  end

  describe 'PTY.spawn' do
    it 'refuses claude' do
      expect { PTY.spawn('claude') { nil } }
        .to raise_error(SpawnGuardError)
    end
  end
end
