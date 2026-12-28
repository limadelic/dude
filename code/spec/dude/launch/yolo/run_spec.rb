require_relative '../../../spec_helper'
require 'dude/launch/yolo'

module Dude
  module Launch
    describe Yolo, '#run' do
      let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }
      let(:note) { 'u have been restarted continue if needed' }
      let(:agents) { %w[claude agents --dangerously-skip-permissions] }
      let(:resume) do
        ['claude', '--dangerously-skip-permissions', '-c', note]
      end
      let(:sut) { described_class.new }

      before do
        mock(files).mktmpdir('dude') do |&block|
          block ? block.call('/t') : '/t'
        end
        stub(env)['SSH_CONNECTION'] { nil }
        stub(env)['SHELL'] { nil }
      end

      def exit_status
        sut.run
        0
      rescue SystemExit => e
        e.status
      end

      context 'when claude starts' do
        before do
          mock(Shell).run(flag, *agents) { true }
          mock(files).file?('/t/restart') { false }
          dont_allow(env).[]=('DUDE_RESTART', anything)
        end

        it('runs claude agents with the skip flag') do
          expect(exit_status).to eq 0
        end

        it('does not set DUDE_RESTART in ENV') do
          exit_status
        end

        it('gives claude the flag path in DUDE_RESTART') do
          expect(exit_status).to eq 0
        end

        context 'when a restart file is in the current folder' do
          before do
            dont_allow(files).file?('restart')
            dont_allow(files).delete('restart')
          end

          it('leaves a restart file in the current folder alone') do
            expect(exit_status).to eq 0
          end
        end
      end

      context 'when the flag is left by a run' do
        before do
          mock(Shell).run(flag, *agents) { true }.ordered
          mock(files).file?('/t/restart') { true }.ordered
          mock(files).delete('/t/restart').once.ordered
          mock(Shell).run(flag, *resume) { true }.ordered
          mock(files).file?('/t/restart') { false }.ordered
        end

        it('resumes with the flag removed') do
          expect(exit_status).to eq 0
        end
      end
    end
  end
end
