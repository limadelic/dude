require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/paint'

module Dude
  module Dudes
    describe Paint do
      let(:sut) { described_class.new(session_id, color) }
      let(:session_id) { 'sid-1' }
      let(:color) { 'green' }
      let(:jobs) do
        [
          {
            dir: '/fixture/jobs/fan',
            sessionId: 'sid-1',
            resumeSessionId: nil
          },
          {
            dir: '/fixture/jobs/owl',
            sessionId: 'sid-2',
            resumeSessionId: 'sid-3'
          }
        ]
      end
      let(:reader) { Object.new }
      let(:fan) { Object.new }
      let(:owl) { Object.new }

      before do
        stub(Claude::Job::Reader).new { reader }
        stub(reader).call { jobs }
        stub(Claude::Job::StateFile).new('/fixture/jobs/fan/state.json') { fan }
        stub(Claude::Job::StateFile).new('/fixture/jobs/owl/state.json') { owl }
      end

      describe '#call' do
        context 'when the session has a job' do
          before { mock(fan).merge('color' => 'green') }

          it('returns true when painted') { expect(sut.call).to be(true) }

          it('merges the color into the state file') { sut.call }
        end

        context 'when the color is default' do
          let(:color) { 'default' }

          before { mock(fan).remove('color') }

          it('returns true for a default color') do
            expect(sut.call).to be(true)
          end

          it('removes the color from the state file') { sut.call }
        end

        context 'when the color is only a part of default' do
          let(:color) { 'fault' }

          before { mock(fan).merge('color' => 'fault') }

          it('merges a color that is only a part of default') { sut.call }
        end

        context 'when the color is red' do
          let(:color) { 'red' }

          before { mock(fan).merge('color' => 'red') }

          it('merges red, the color given') { sut.call }
        end

        context 'when the session is the resume session of a job' do
          let(:session_id) { 'sid-3' }

          before { mock(owl).merge('color' => 'green') }

          it('returns true for a resume session') do
            expect(sut.call).to be(true)
          end

          it('paints the job of the resume session') { sut.call }
        end

        context 'when two jobs have the session' do
          let(:jobs) do
            [
              {
                dir: '/fixture/jobs/fan',
                sessionId: 'sid-1',
                resumeSessionId: nil
              },
              {
                dir: '/fixture/jobs/owl',
                sessionId: 'sid-1',
                resumeSessionId: nil
              }
            ]
          end

          before do
            mock(fan).merge('color' => 'green')
            dont_allow(owl).merge
          end

          it('paints only the first job of the session') { sut.call }
        end

        context 'when no job has the session' do
          let(:session_id) { 'sid-9' }

          before do
            dont_allow(fan).merge
            dont_allow(owl).merge
          end

          it('returns false when no job matches') do
            expect(sut.call).to be(false)
          end

          it('paints no state file when no job matches') { sut.call }
        end

        context 'when the session is nil' do
          let(:session_id) { nil }
          let(:jobs) do
            [{ dir: '/fixture/jobs/fan', sessionId: nil, resumeSessionId: nil }]
          end

          before { dont_allow(fan).merge }

          it('returns false for a nil session') do
            expect(sut.call).to be(false)
          end

          it('paints no state file for a nil session') { sut.call }
        end
      end
    end
  end
end
