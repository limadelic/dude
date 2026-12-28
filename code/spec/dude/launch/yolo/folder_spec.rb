require_relative '../../../spec_helper'
require 'dude/launch/yolo'

module Dude
  module Launch
    describe Yolo, 'the private folder' do
      let(:folder) { Object.new }
      let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }
      let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
      let(:resume) do
        [
          'claude', '--dangerously-skip-permissions', '-c',
          'u have been restarted continue if needed'
        ]
      end
      let(:sut) { described_class.new }

      before do
        mock(files).mktmpdir('dude') { |&block| in_folder(&block) }
        mock(folder).open.ordered
        stub(env)['SSH_CONNECTION'] { nil }
        stub(env)['SHELL'] { nil }
      end

      def in_folder(&block)
        return '/t' unless block

        with_folder(&block)
      end

      def with_folder
        folder.open
        yield '/t'
      ensure
        folder.close
      end

      def exit_status
        sut.run
        0
      rescue SystemExit => e
        e.status
      end

      context 'when claude runs in the private folder' do
        before do
          mock(Shell).run(flag, *agents) { true }.ordered
          mock(files).file?('/t/restart') { false }
          mock(folder).close.ordered
        end

        it('runs claude inside the private folder') do
          expect(exit_status).to eq 0
        end

        it('removes the private folder after a good run') do
          expect(exit_status).to eq 0
        end
      end

      context 'when a resumed run runs in the private folder' do
        before do
          mock(Shell).run(flag, *agents) { true }.ordered
          mock(files).file?('/t/restart') { true }.ordered
          mock(files).delete('/t/restart').ordered
          mock(Shell).run(flag, *resume) { true }.ordered
          mock(files).file?('/t/restart') { false }.ordered
          mock(folder).close.ordered
        end

        it('resumes inside the private folder') do
          expect(exit_status).to eq 0
        end

        it('removes the private folder after a resumed run') do
          expect(exit_status).to eq 0
        end
      end

      context 'when claude cannot start in the private folder' do
        before do
          mock(Shell).run(flag, *agents) { nil }.ordered
          mock(terminal).warn('command not found: claude')
          mock(folder).close.ordered
        end

        it('exits 127 when claude cannot start') do
          expect(exit_status).to eq 127
        end

        it('removes the private folder when claude cannot start') do
          expect(exit_status).to eq 127
        end
      end

      context 'when claude fails in the private folder' do
        before do
          mock(ExitCode).of(anything) { 3 }
          mock(Shell).run(flag, *agents) { false }.ordered
          mock(files).file?('/t/restart') { false }
          mock(folder).close.ordered
        end

        it('exits with the status of claude') do
          expect(exit_status).to eq 3
        end

        it('removes the private folder when claude fails') do
          expect(exit_status).to eq 3
        end
      end
    end
  end
end
