require_relative '../../spec_helper'
require 'dude/launch/yolo'

describe Dude::Launch::Yolo, 'the defaults' do
  include RR::DSL

  let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
  let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }

  def exit_status(yolo)
    yolo.run
    0
  rescue SystemExit => e
    e.status
  end

  context 'when ENV is the default env' do
    let(:yolo) { described_class.new }

    before do
      mock(env)['SSH_CONNECTION'] { '' }
      mock(files).mktmpdir('dude') { |&block| block ? block.call('/t') : '/t' }
      stub(files).file?('/t/restart') { false }
      mock(Dude::Shell).run(flag, *agents) { true }
    end

    it('takes ENV by default') do
      expect(exit_status(yolo)).to eq 0
    end
  end

  context 'when Shell is the default sh' do
    let(:yolo) { described_class.new }

    before do
      stub(env)['SSH_CONNECTION'] { '' }
      mock(files).mktmpdir('dude') { |&block| block ? block.call('/t') : '/t' }
      stub(files).file?('/t/restart') { false }
      mock(Dude::Shell).run(flag, *agents) { true }
    end

    it('takes Shell by default') do
      expect(exit_status(yolo)).to eq 0
    end
  end

  context 'when Files is the default files' do
    let(:yolo) { described_class.new }

    before do
      stub(env)['SSH_CONNECTION'] { '' }
      mock(Dude::Files).mktmpdir('dude') do |&block|
        block ? block.call('/t') : '/t'
      end
      mock(Dude::Files).file?('/t/restart') { false }
      mock(Dude::Shell).run(flag, *agents) { true }
    end

    it('takes Files by default') do
      expect(exit_status(yolo)).to eq 0
    end
  end
end

describe Dude::Launch::Yolo, 'the keychain unlock' do
  include RR::DSL

  let(:ssh) { '10.0.0.1 22 10.0.0.2 22' }
  let(:unlocked) { nil }
  let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }
  let(:keychain) { '/k/Library/Keychains/login.keychain-db' }
  let(:security) { ['security', 'unlock-keychain', keychain] }
  let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
  let(:continue) { 'u have been restarted continue if needed' }
  let(:resume) { ['claude', '--dangerously-skip-permissions', '-c', continue] }
  let(:sut) { described_class.new }

  before do
    mock(files).mktmpdir('dude') { |&block| block ? block.call('/t') : '/t' }
    stub(Dude::Env).home { '/k' }
    stub(env)['SSH_CONNECTION'] { ssh }
    stub(env)['KEYCHAIN_UNLOCKED'] { unlocked }
    stub(env)['SHELL'] { nil }
  end

  def exit_status
    sut.run
    0
  rescue SystemExit => e
    e.status
  end

  context 'over ssh' do
    before do
      stub(env).[]=('KEYCHAIN_UNLOCKED', 'true')
      mock(Dude::Shell).run(*security) { true }.ordered
      mock(Dude::Shell).run(flag, *agents) { true }.ordered
      stub(files).file?('/t/restart') { false }
    end

    it('unlocks the keychain over ssh, before claude starts') do
      expect(exit_status).to eq 0
    end
  end

  context 'when the resume run starts over ssh' do
    before do
      mock(Dude::Shell).run(*security) { true }.ordered
      mock(env).[]=('KEYCHAIN_UNLOCKED', 'true').ordered
      mock(Dude::Shell).run(flag, *agents) { true }.ordered
      mock(files).file?('/t/restart') { true }.ordered
      mock(files).delete('/t/restart').ordered
      mock(Dude::Shell).run(flag, *resume) { true }.ordered
      mock(files).file?('/t/restart') { false }.ordered
    end

    it('has KEYCHAIN_UNLOCKED set when the resume run starts over ssh') do
      expect(exit_status).to eq 0
    end
  end

  context 'when the unlock fails' do
    before do
      mock(Dude::Shell).run(*security) { false }
      mock(env).[]=('KEYCHAIN_UNLOCKED', 'true')
      mock(Dude::Shell).run(flag, *agents) { true }
      stub(files).file?('/t/restart') { false }
    end

    it('sets KEYCHAIN_UNLOCKED and still starts claude when unlock fails') do
      exit_status
    end
  end

  context 'when the unlock is not due' do
    before do
      dont_allow(Dude::Shell).run('security', anything, anything)
      stub(Dude::Shell).run(flag, *agents) { true }
      stub(files).file?('/t/restart') { false }
    end

    context 'without ssh' do
      let(:ssh) { nil }

      it('does not unlock without ssh') do
        expect(exit_status).to eq 0
      end
    end

    context 'when SSH_CONNECTION is empty' do
      let(:ssh) { '' }

      it('does not unlock when SSH_CONNECTION is empty') do
        expect(exit_status).to eq 0
      end
    end

    context 'when KEYCHAIN_UNLOCKED is set' do
      let(:unlocked) { 'true' }

      it('does not unlock when KEYCHAIN_UNLOCKED is set') do
        expect(exit_status).to eq 0
      end
    end
  end

  context 'when KEYCHAIN_UNLOCKED is empty' do
    let(:unlocked) { '' }

    before do
      mock(Dude::Shell).run(*security) { true }
      stub(env).[]=('KEYCHAIN_UNLOCKED', 'true')
      stub(Dude::Shell).run(flag, *agents) { true }
      stub(files).file?('/t/restart') { false }
    end

    it('unlocks when KEYCHAIN_UNLOCKED is empty') do
      expect(exit_status).to eq 0
    end
  end
end
