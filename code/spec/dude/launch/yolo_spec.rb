require_relative '../../spec_helper'
require 'dude/launch/yolo'

module Dude
  module Launch
    describe Yolo, 'the defaults' do
      let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
      let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }

      def exit_status(yolo)
        yolo.run
        0
      rescue SystemExit => e
        e.status
      end

      context 'when the run starts with no ssh' do
        let(:yolo) { described_class.new }

        before do
          mock(Env)['SSH_CONNECTION'] { '' }
          mock(Files).mktmpdir('dude') do |&block|
            block ? block.call('/t') : '/t'
          end
          stub(Files).file?('/t/restart') { false }
          mock(Shell).run(flag, *agents) { true }
        end

        it('starts claude with no ssh') { expect(exit_status(yolo)).to eq 0 }
      end

      context 'when Files supplies the temp dir' do
        let(:yolo) { described_class.new }

        before do
          stub(Env)['SSH_CONNECTION'] { '' }
          mock(Files).mktmpdir('dude') do |&block|
            block ? block.call('/t') : '/t'
          end
          mock(Files).file?('/t/restart') { false }
          mock(Shell).run(flag, *agents) { true }
        end

        it('starts claude with Files') do
          expect(exit_status(yolo)).to eq 0
        end
      end
    end
  end
end

module Dude
  module Launch
    describe Yolo, 'the keychain unlock' do
      let(:ssh) { '10.0.0.1 22 10.0.0.2 22' }
      let(:unlocked) { nil }
      let(:store) { {} }
      let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }
      let(:keychain) { '/k/Library/Keychains/login.keychain-db' }
      let(:security) { ['security', 'unlock-keychain', keychain] }
      let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
      let(:continue) { 'u have been restarted continue if needed' }
      let(:resume) do
        ['claude', '--dangerously-skip-permissions', '-c', continue]
      end
      let(:sut) { described_class.new }

      before do
        mock(Files).mktmpdir('dude') do |&block|
          block ? block.call('/t') : '/t'
        end
        stub(Env).home { '/k' }
        stub(Env)['SSH_CONNECTION'] { ssh }
        stub(Env)['KEYCHAIN_UNLOCKED'] { unlocked }
        stub(Env)['SHELL'] { nil }
      end

      def exit_status
        sut.run
        0
      rescue SystemExit => e
        e.status
      end

      context 'over ssh' do
        before do
          stub(Env).[]=('KEYCHAIN_UNLOCKED', 'true')
          mock(Shell).run(*security) { true }.ordered
          mock(Shell).run(flag, *agents) { true }.ordered
          stub(Files).file?('/t/restart') { false }
        end

        it('unlocks the keychain over ssh, before claude starts') do
          expect(exit_status).to eq 0
        end
      end

      context 'when the resume run starts over ssh' do
        before do
          stub(Env)['KEYCHAIN_UNLOCKED'] { store['KEYCHAIN_UNLOCKED'] }
          mock(Shell).run(*security) { true }.ordered
          mock(Env).[]=('KEYCHAIN_UNLOCKED', 'true') do |key, value|
            store[key] = value
          end.ordered
          mock(Shell).run(flag, *agents) { true }.ordered
          mock(Files).file?('/t/restart') { true }.ordered
          mock(Files).delete('/t/restart').ordered
          mock(Shell).run(flag, *resume) do
            store['KEYCHAIN_UNLOCKED'] == 'true'
          end.ordered
          mock(Files).file?('/t/restart') { false }.ordered
        end

        it('has KEYCHAIN_UNLOCKED set when the resume run starts over ssh') do
          expect(exit_status).to eq 0
        end
      end

      context 'when the unlock fails' do
        before do
          mock(Shell).run(*security) { false }
          mock(Env).[]=('KEYCHAIN_UNLOCKED', 'true')
          mock(Shell).run(flag, *agents) { true }
          stub(Files).file?('/t/restart') { false }
        end

        it(
          'sets KEYCHAIN_UNLOCKED and still starts claude when unlock fails'
        ) do
          exit_status
        end
      end

      context 'when the unlock is not due' do
        before do
          dont_allow(Shell).run('security', anything, anything)
          stub(Shell).run(flag, *agents) { true }
          stub(Files).file?('/t/restart') { false }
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
          mock(Shell).run(*security) { true }
          stub(Env).[]=('KEYCHAIN_UNLOCKED', 'true')
          stub(Shell).run(flag, *agents) { true }
          stub(Files).file?('/t/restart') { false }
        end

        it('unlocks when KEYCHAIN_UNLOCKED is empty') do
          expect(exit_status).to eq 0
        end
      end
    end
  end
end
