require_relative '../../spec_helper'
require 'dude/launch/yolo'

describe Dude::Launch::Yolo, 'the defaults' do
  include RR::DSL

  let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
  let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:sh) { Object.new }

  def exit_status(yolo)
    yolo.run
    0
  rescue SystemExit => e
    e.status
  end

  context 'when ENV is the default env' do
    let(:yolo) { described_class.new(files: files, dirs: dirs, sh: sh) }

    before do
      mock(ENV)['SSH_CONNECTION'] { '' }
      mock(dirs).mktmpdir('dude') { |&block| block ? block.call('/t') : '/t' }
      stub(files).join { '/t/restart' }
      stub(files).file?('/t/restart') { false }
      mock(sh).system(flag, *agents) { true }
    end

    it('takes ENV by default') do
      expect(exit_status(yolo)).to eq 0
    end
  end

  context 'when Kernel is the default system' do
    let(:yolo) { described_class.new(env: {}, files: files, dirs: dirs) }

    before do
      mock(dirs).mktmpdir('dude') { |&block| block ? block.call('/t') : '/t' }
      stub(files).join { '/t/restart' }
      stub(files).file?('/t/restart') { false }
      mock(Kernel).system(flag, *agents) { true }
    end

    it('takes Kernel by default') do
      expect(exit_status(yolo)).to eq 0
    end
  end

  context 'when File is the default files' do
    let(:yolo) { described_class.new(env: {}, dirs: dirs, sh: sh) }

    before do
      mock(dirs).mktmpdir('dude') { |&block| block ? block.call('/t') : '/t' }
      mock(File).join('/t', 'restart') { '/t/restart' }
      mock(File).file?('/t/restart') { false }
      mock(sh).system(flag, *agents) { true }
    end

    it('takes File by default') do
      expect(exit_status(yolo)).to eq 0
    end
  end

  context 'when Dir is the default dirs' do
    let(:yolo) { described_class.new(env: {}, files: files, sh: sh) }

    before do
      mock(Dir).mktmpdir('dude') { |&block| block ? block.call('/t') : '/t' }
      stub(files).join { '/t/restart' }
      stub(files).file?('/t/restart') { false }
      mock(sh).system(flag, *agents) { true }
    end

    it('takes Dir by default') do
      expect(exit_status(yolo)).to eq 0
    end
  end
end

describe Dude::Launch::Yolo, 'the keychain unlock' do
  include RR::DSL

  let(:env) { { 'SSH_CONNECTION' => '10.0.0.1 22 10.0.0.2 22' } }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:sh) { Object.new }
  let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }
  let(:keychain) { '/k/login.keychain-db' }
  let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
  let(:continue) { 'u have been restarted continue if needed' }
  let(:resume) { ['claude', '--dangerously-skip-permissions', '-c', continue] }
  let(:sut) { described_class.new(env: env, files: files, dirs: dirs, sh: sh) }

  before do
    mock(dirs).mktmpdir('dude') { |&block| block ? block.call('/t') : '/t' }
    stub(files).join('/t', 'restart') { '/t/restart' }
    stub(files).expand_path('~/Library/Keychains/login.keychain-db') do
      keychain
    end
  end

  def exit_status
    sut.run
    0
  rescue SystemExit => e
    e.status
  end

  context 'over ssh' do
    before do
      mock(sh).system('security', 'unlock-keychain', keychain) { true }.ordered
      mock(sh).system(flag, *agents) { true }.ordered
      stub(files).file?('/t/restart') { false }
    end

    it('unlocks the keychain over ssh, before claude starts') do
      expect(exit_status).to eq 0
    end
  end

  context 'when the resume run starts over ssh' do
    before do
      mock(sh).system('security', 'unlock-keychain', keychain) { true }
      mock(sh).system(flag, *agents) { true }
      mock(files).file?('/t/restart') { true }.ordered
      mock(files).delete('/t/restart').ordered
      mock(sh).system(flag, *resume) {
        env['KEYCHAIN_UNLOCKED'] == 'true'
      }.ordered
      mock(files).file?('/t/restart') { false }.ordered
    end

    it('has KEYCHAIN_UNLOCKED set when the resume run starts over ssh') do
      expect(exit_status).to eq 0
    end
  end

  context 'when the unlock fails' do
    before do
      mock(sh).system('security', 'unlock-keychain', keychain) { false }
      mock(sh).system(flag, *agents) { true }
      stub(files).file?('/t/restart') { false }
    end

    it('sets KEYCHAIN_UNLOCKED and still starts claude when unlock fails') do
      expect { exit_status }.to change { env['KEYCHAIN_UNLOCKED'] }.to('true')
    end
  end

  context 'when the unlock is not due' do
    before do
      dont_allow(sh).system('security', anything, anything)
      stub(sh).system(flag, *agents) { true }
      stub(files).file?('/t/restart') { false }
    end

    context 'without ssh' do
      let(:env) { {} }

      it('does not unlock without ssh') do
        expect(exit_status).to eq 0
      end
    end

    context 'when SSH_CONNECTION is empty' do
      let(:env) { { 'SSH_CONNECTION' => '' } }

      it('does not unlock when SSH_CONNECTION is empty') do
        expect(exit_status).to eq 0
      end
    end

    context 'when KEYCHAIN_UNLOCKED is set' do
      let(:env) { env_with('KEYCHAIN_UNLOCKED' => 'true') }

      it('does not unlock when KEYCHAIN_UNLOCKED is set') do
        expect(exit_status).to eq 0
      end
    end
  end

  context 'when KEYCHAIN_UNLOCKED is empty' do
    let(:env) { env_with('KEYCHAIN_UNLOCKED' => '') }

    before do
      mock(sh).system('security', 'unlock-keychain', keychain) { true }
      stub(sh).system(flag, *agents) { true }
      stub(files).file?('/t/restart') { false }
    end

    it('unlocks when KEYCHAIN_UNLOCKED is empty') do
      expect(exit_status).to eq 0
    end
  end

  def env_with(extra)
    { 'SSH_CONNECTION' => '10.0.0.1 22 10.0.0.2 22' }.merge(extra)
  end
end
