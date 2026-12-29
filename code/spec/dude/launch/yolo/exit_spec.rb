require_relative '../../../spec_helper'
require 'dude/launch/yolo'

module Dude
  module Launch
    describe Yolo, 'resume and exit' do
      let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }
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
        stub(Env)['SSH_CONNECTION'] { nil }
        stub(Env)['SHELL'] { '/usr/bin/fish' }
      end

      def exit_status
        sut.run
        0
      rescue SystemExit => e
        e.status
      end

      context 'when claude starts' do
        before { mock(Shell).run(flag, *agents) { true } }

        context 'when the flag is left once' do
          before do
            mock(Files).file?('/t/restart') { true }.ordered
            mock(Files).delete('/t/restart').ordered
            mock(Shell).run(flag, *resume) { true }.ordered
            mock(Files).file?('/t/restart') { false }.ordered
          end

          it('resumes with no shell when SHELL is fish') do
            expect(exit_status).to eq 0
          end
        end

        context 'when a resumed run leaves the flag' do
          before do
            mock(Files).file?('/t/restart') { true }.ordered
            mock(Files).delete('/t/restart').ordered
            mock(Shell).run(flag, *resume) { true }.ordered
            mock(Files).file?('/t/restart') { true }.ordered
            mock(Files).delete('/t/restart').ordered
            mock(Shell).run(flag, *resume) { true }.ordered
            mock(Files).file?('/t/restart') { false }.ordered
          end

          it('resumes again while a resumed run leaves the flag') do
            expect(exit_status).to eq 0
          end
        end

        context 'when the restart fails' do
          before do
            mock(ExitCode).of(anything) { 3 }
            mock(Files).file?('/t/restart') { true }.ordered
            mock(Files).delete('/t/restart').ordered
            mock(Shell).run(flag, *resume) { false }.ordered
            mock(Files).file?('/t/restart') { false }.ordered
          end

          it('exits with the status of a restart that fails') do
            expect(exit_status).to eq 3
          end
        end

        context 'when claude ends with 0' do
          before { mock(Files).file?('/t/restart') { false } }

          it('exits with 0 when claude ends with 0') do
            expect(exit_status).to eq 0
          end
        end
      end

      context 'when claude cannot start' do
        before do
          mock(Shell).run(flag, *agents) { nil }
          mock(Terminal).warn('command not found: claude')
        end

        it('prints a line when claude cannot start') { exit_status }

        it('exits 127 when claude cannot start') do
          expect(exit_status).to eq 127
        end
      end

      context 'when claude fails' do
        before do
          mock(ExitCode).of(anything) { 3 }
          mock(Shell).run(flag, *agents) { false }
        end

        context 'when no restart is asked' do
          before do
            mock(Files).file?('/t/restart') { false }
            dont_allow(Terminal).warn
          end

          it('prints no line when claude fails') { exit_status }

          it('exits with the status of claude when claude fails') do
            expect(exit_status).to eq 3
          end
        end

        context 'when the restart runs' do
          before do
            mock(Files).file?('/t/restart') { true }.ordered
            mock(Files).delete('/t/restart').ordered
            mock(Shell).run(flag, *resume) { true }.ordered
            mock(Files).file?('/t/restart') { false }.ordered
          end

          it(
            'restarts after an error and exits with the status of the last run'
          ) do
            expect(exit_status).to eq 0
          end
        end
      end

      context 'when claude is killed' do
        before do
          mock(ExitCode).of(anything) { 143 }
          mock(Shell).run(flag, *agents) { false }
          mock(Files).file?('/t/restart') { false }
        end

        it('exits with the code that ExitCode gives when claude is killed') do
          expect(exit_status).to eq 143
        end
      end
    end
  end
end
