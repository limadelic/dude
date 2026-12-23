require_relative '../spec_helper'
require 'dude/yolo'
require 'tmpdir'

describe Dude::Yolo do
  include RR::DSL

  let(:sut) { described_class.new }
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

  describe '#run' do
    it 'runs claude agents with the skip flag' do
      mock(sut).system(
        'claude', 'agents', '--dangerously-skip-permissions'
      ) { true }
      sut.run
    end

    it 'passes the args after the skip flag' do
      mock(sut).system(
        'claude', 'agents', '--dangerously-skip-permissions', '--model', 'opus'
      ) { true }
      sut.run('--model', 'opus')
    end

    it 'resumes without args when a restart file is there' do
      File.write('restart', '')
      mock(sut).system('zsh', '-c', resume) { true }
      sut.run('--model', 'opus')
      expect(File.exist?('restart')).to be false
    end

    it 'resumes again while a resumed run leaves a restart file' do
      File.write('restart', '')
      mock(sut).system('zsh', '-c', resume) { File.write('restart', '') }
      mock(sut).system('zsh', '-c', resume) { File.write('restart', '') }
      mock(sut).system('zsh', '-c', resume) { true }
      sut.run
      expect(File.exist?('restart')).to be false
    end

    it 'prints a line and exits 127 when claude cannot start' do
      mock(sut).system(*agents) { nil }
      status = nil
      expect do
        expect { sut.run }.to raise_error(SystemExit) do |error|
          status = error.status
        end
      end.to output("command not found: claude\n").to_stderr
      expect(status).to eq 127
    end

    it 'does not exit when claude runs and fails' do
      mock(sut).system(*agents) { false }
      expect { sut.run }.not_to raise_error
    end
  end

  describe 'the keychain unlock' do
    it 'unlocks the keychain over ssh, before claude starts' do
      ENV['SSH_CONNECTION'] = '10.0.0.1 22 10.0.0.2 22'
      ENV.delete('KEYCHAIN_UNLOCKED')
      mock(sut).system('security', 'unlock-keychain', keychain) { true }.ordered
      mock(sut).system(
        'claude', 'agents', '--dangerously-skip-permissions'
      ) { true }.ordered
      sut.run
    end

    it 'has KEYCHAIN_UNLOCKED set when the resume run starts over ssh' do
      ENV['SSH_CONNECTION'] = '10.0.0.1 22 10.0.0.2 22'
      ENV.delete('KEYCHAIN_UNLOCKED')
      File.write('restart', '')
      mock(sut).system('security', 'unlock-keychain', keychain) { true }
      mock(sut).system('zsh', '-c', resume) do
        expect(ENV['KEYCHAIN_UNLOCKED']).to eq('true')
        true
      end
      sut.run
    end

    it 'sets KEYCHAIN_UNLOCKED and still starts claude when the unlock fails' do
      ENV['SSH_CONNECTION'] = '10.0.0.1 22 10.0.0.2 22'
      ENV.delete('KEYCHAIN_UNLOCKED')
      mock(sut).system('security', 'unlock-keychain', keychain) { false }
      mock(sut).system(
        'claude', 'agents', '--dangerously-skip-permissions'
      ) { true }
      sut.run
      expect(ENV['KEYCHAIN_UNLOCKED']).to eq('true')
    end

    it 'does not unlock without ssh' do
      ENV.delete('SSH_CONNECTION')
      ENV.delete('KEYCHAIN_UNLOCKED')
      dont_allow(sut).system('security', anything, anything)
      stub(sut).system(*agents) { true }
      sut.run
    end

    it 'does not unlock when SSH_CONNECTION is empty' do
      ENV['SSH_CONNECTION'] = ''
      ENV.delete('KEYCHAIN_UNLOCKED')
      dont_allow(sut).system('security', anything, anything)
      stub(sut).system(*agents) { true }
      sut.run
    end

    it 'does not unlock when KEYCHAIN_UNLOCKED is set' do
      ENV['SSH_CONNECTION'] = '10.0.0.1 22 10.0.0.2 22'
      ENV['KEYCHAIN_UNLOCKED'] = 'true'
      dont_allow(sut).system('security', anything, anything)
      stub(sut).system(*agents) { true }
      sut.run
    end

    it 'unlocks when KEYCHAIN_UNLOCKED is empty' do
      ENV['SSH_CONNECTION'] = '10.0.0.1 22 10.0.0.2 22'
      ENV['KEYCHAIN_UNLOCKED'] = ''
      mock(sut).system('security', 'unlock-keychain', keychain) { true }
      stub(sut).system(*agents) { true }
      sut.run
    end
  end
end
