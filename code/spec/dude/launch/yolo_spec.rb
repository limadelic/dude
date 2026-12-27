require_relative '../../spec_helper'
require 'dude/launch/yolo'
require 'tmpdir'

describe Dude::Launch::Yolo do
  include RR::DSL

  let(:sh) { Kernel }
  let(:sut) { described_class.new(ENV, File, Dir, sh) }
  let(:resume) do
    'source ~/.zshrc; claude --dangerously-skip-permissions ' \
      '-c "u have been restarted continue if needed"'
  end
  let(:keychain) { File.expand_path('~/Library/Keychains/login.keychain-db') }
  let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }

  around do |example|
    Dir.mktmpdir { |dir| Dir.chdir(dir) { example.run } }
  end

  around do |example|
    shell, path = ENV.values_at('SHELL', 'PATH')
    File.write('zsh', '')
    File.chmod(0o755, 'zsh')
    ENV['SHELL'] = File.expand_path('zsh')
    ENV['PATH'] = "#{Dir.pwd}:#{path}"
    example.run
  ensure
    ENV['SHELL'] = shell
    ENV['PATH'] = path
  end

  around do |example|
    saved = ENV.to_h.slice('SSH_CONNECTION', 'KEYCHAIN_UNLOCKED')
    begin
      ENV.delete('SSH_CONNECTION')
      ENV.delete('KEYCHAIN_UNLOCKED')
      example.run
    ensure
      ENV.delete('SSH_CONNECTION')
      ENV.delete('KEYCHAIN_UNLOCKED')
      ENV.update(saved)
    end
  end

  def flag_in(env)
    env.fetch('DUDE_RESTART')
  end

  def leave_flag(env)
    File.write(flag_in(env), '')
    true
  end

  def fail_with(code)
    system('sh', '-c', "exit #{code}")
  end

  describe '#run' do
    it 'runs claude agents with the skip flag' do
      mock(sh).system(anything, *agents) { true }
      sut.run
    end

    it 'gives claude the flag path in DUDE_RESTART, in a folder of its own' do
      mock(sh).system(anything, *agents) do |env, *|
        expect(File.basename(flag_in(env))).to eq 'restart'
        expect(File.directory?(File.dirname(flag_in(env)))).to be true
        true
      end
      sut.run
    end

    it 'does not set DUDE_RESTART in ENV' do
      mock(sh).system(anything, *agents) { true }
      sut.run
      expect(ENV.key?('DUDE_RESTART')).to be false
    end

    it 'removes the private folder after the run' do
      flag = nil
      mock(sh).system(anything, *agents) do |env, *|
        flag = flag_in(env)
        true
      end
      sut.run
      expect(File.exist?(File.dirname(flag))).to be false
    end

    it 'leaves a restart file in the current folder alone' do
      File.write('restart', '')
      mock(sh).system(anything, *agents) { true }
      sut.run
      expect(File.exist?('restart')).to be true
    end

    it 'resumes without args when the flag is left by the first run' do
      mock(sh).system(anything, *agents) { |env, *| leave_flag(env) }
      mock(sh).system(anything, 'zsh', '-c', resume) { true }
      sut.run
      expect(File.exist?('restart')).to be false
    end

    it 'resumes with no shell when SHELL is fish' do
      ENV['SHELL'] = '/usr/bin/fish'
      mock(sh).system(anything, *agents) { |env, *| leave_flag(env) }
      mock(sh).system(
        anything, 'claude', '--dangerously-skip-permissions',
        '-c', 'u have been restarted continue if needed'
      ) { true }
      sut.run
    end

    it 'resumes again while a resumed run leaves the flag' do
      mock(sh).system(anything, *agents) { |env, *| leave_flag(env) }
      mock(sh).system(anything, 'zsh', '-c', resume) do |env, *|
        leave_flag(env)
      end
      mock(sh).system(anything, 'zsh', '-c', resume) do |env, *|
        leave_flag(env)
      end
      mock(sh).system(anything, 'zsh', '-c', resume) { true }
      sut.run
    end

    it 'removes the private folder when a resumed run ends' do
      flag = nil
      mock(sh).system(anything, *agents) do |env, *|
        flag = flag_in(env)
        leave_flag(env)
      end
      mock(sh).system(anything, 'zsh', '-c', resume) { true }
      sut.run
      expect(File.exist?(File.dirname(flag))).to be false
    end

    it 'prints a line and exits 127 when claude cannot start' do
      mock(sh).system(anything, *agents) { nil }
      status = nil
      expect do
        expect { sut.run }.to raise_error(SystemExit) do |error|
          status = error.status
        end
      end.to output("command not found: claude\n").to_stderr
      expect(status).to eq 127
    end

    it 'removes the private folder when claude cannot start' do
      flag = nil
      mock(sh).system(anything, *agents) do |env, *|
        flag = flag_in(env)
        nil
      end
      expect { sut.run }.to raise_error(SystemExit)
      expect(File.exist?(File.dirname(flag))).to be false
    end

    it 'exits with the status of claude when claude fails' do
      mock(sh).system(anything, *agents) { fail_with(3) }
      expect { sut.run }.to raise_error(SystemExit) do |error|
        expect(error.status).to eq 3
      end
    end

    it 'exits with 128 plus the signal when claude is killed' do
      mock(sh).system(anything, *agents) do
        system('sh', '-c', 'kill -TERM $$')
      end
      expect { sut.run }.to raise_error(SystemExit) do |error|
        expect(error.status).to eq 143
      end
    end

    it 'restarts after an error and exits with the status of the last run' do
      mock(sh).system(anything, *agents) do |env, *|
        leave_flag(env)
        fail_with(3)
      end
      mock(sh).system(anything, 'zsh', '-c', resume) { true }
      expect { sut.run }.not_to raise_error
    end

    it 'exits with the status of a restart that fails' do
      mock(sh).system(anything, *agents) { |env, *| leave_flag(env) }
      mock(sh).system(anything, 'zsh', '-c', resume) { fail_with(3) }
      expect { sut.run }.to raise_error(SystemExit) do |error|
        expect(error.status).to eq 3
      end
    end

    it 'removes the private folder when claude fails' do
      flag = nil
      mock(sh).system(anything, *agents) do |env, *|
        flag = flag_in(env)
        fail_with(3)
      end
      expect { sut.run }.to raise_error(SystemExit)
      expect(File.exist?(File.dirname(flag))).to be false
    end

    it 'prints no line when claude fails' do
      mock(sh).system(anything, *agents) { fail_with(3) }
      expect do
        expect do
          expect { sut.run }.to raise_error(SystemExit)
        end.not_to output.to_stdout
      end.not_to output.to_stderr
    end
  end

  describe 'the keychain unlock' do
    before { ENV['SSH_CONNECTION'] = '10.0.0.1 22 10.0.0.2 22' }

    it 'unlocks the keychain over ssh, before claude starts' do
      mock(sh).system('security', 'unlock-keychain', keychain) { true }.ordered
      mock(sh).system(anything, *agents) { true }.ordered
      sut.run
    end

    it 'has KEYCHAIN_UNLOCKED set when the resume run starts over ssh' do
      mock(sh).system('security', 'unlock-keychain', keychain) { true }
      mock(sh).system(anything, *agents) { |env, *| leave_flag(env) }
      mock(sh).system(anything, 'zsh', '-c', resume) do
        expect(ENV['KEYCHAIN_UNLOCKED']).to eq('true')
        true
      end
      sut.run
    end

    it 'sets KEYCHAIN_UNLOCKED and still starts claude when the unlock fails' do
      mock(sh).system('security', 'unlock-keychain', keychain) { false }
      mock(sh).system(anything, *agents) { true }
      sut.run
      expect(ENV['KEYCHAIN_UNLOCKED']).to eq('true')
    end

    it 'does not unlock without ssh' do
      ENV.delete('SSH_CONNECTION')
      dont_allow(sh).system('security', anything, anything)
      stub(sh).system(anything, *agents) { true }
      sut.run
    end

    it 'does not unlock when SSH_CONNECTION is empty' do
      ENV['SSH_CONNECTION'] = ''
      dont_allow(sh).system('security', anything, anything)
      stub(sh).system(anything, *agents) { true }
      sut.run
    end

    it 'does not unlock when KEYCHAIN_UNLOCKED is set' do
      ENV['KEYCHAIN_UNLOCKED'] = 'true'
      dont_allow(sh).system('security', anything, anything)
      stub(sh).system(anything, *agents) { true }
      sut.run
    end

    it 'unlocks when KEYCHAIN_UNLOCKED is empty' do
      ENV['KEYCHAIN_UNLOCKED'] = ''
      mock(sh).system('security', 'unlock-keychain', keychain) { true }
      stub(sh).system(anything, *agents) { true }
      sut.run
    end
  end
end
