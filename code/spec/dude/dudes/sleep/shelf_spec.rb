require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/shelf'

module Dude
  module Dudes
    module Sleep
      describe Shelf do
        let(:sut) { described_class.new('robin', session, parked) }
        let(:parked) { Object.new }
        let(:scratch) { Object.new }
        let(:keeper) { Object.new }
        let(:session) { '1f23195b-1111-4222-8333-444455556666' }
        let(:cwd) { '/fixture/dom/robin' }
        let(:job) { '1a2b3c4d' }
        let(:job_path) { '/fixture/.claude/jobs/1a2b3c4d/state.json' }
        let(:job_dir) { '/fixture/.claude/jobs/1a2b3c4d' }
        let(:job_state) do
          { 'sessionId' => session, 'cwd' => cwd, 'state' => 'done' }
        end

        before do
          stub(Claude::Job::Find).session(session) { job_path }
          stub(Claude::Job::State).read(job_path) { job_state }
          stub(parked).read { {} }
          stub(Run::Keep).new(job_path) { keeper }
          stub(keeper).snapshot(job_state) { {} }
        end

        context 'when the job has no open work' do
          before do
            mock(parked).save('robin', session, cwd, nil, { 'job' => job })
            mock(Scratch).new(job) { scratch }
            mock(scratch).shelve(job_dir)
          end

          it('parks the row and moves the job folder') { sut.call }
        end

        context 'when the job was cleared' do
          let(:resume) { '7e7e7e7e-2000-4000-8000-000000000001' }
          let(:job_state) do
            {
              'sessionId' => session, 'resumeSessionId' => resume,
              'cwd' => cwd, 'state' => 'done'
            }
          end

          before do
            mock(parked).save('robin', resume, cwd, nil, { 'job' => job })
            mock(Scratch).new(job) { scratch }
            mock(scratch).shelve(job_dir)
          end

          it('parks the resume session') { sut.call }
        end

        context 'when a row is parked already' do
          before do
            stub(parked).read { { 'robin' => {} } }
            dont_allow(parked).save
            mock(Scratch).new(job) { scratch }
            mock(scratch).shelve(job_dir)
          end

          it('keeps the parked row and moves the folder') { sut.call }
        end

        context 'when the job is working' do
          before do
            stub(Claude::Job::State).read(job_path) do
              job_state.merge('state' => 'working')
            end
            dont_allow(parked).save
            dont_allow(Scratch).new
          end

          it('leaves the job folder where it is') { sut.call }
        end

        context 'when the job is blocked' do
          before do
            stub(Claude::Job::State).read(job_path) do
              job_state.merge('state' => 'blocked')
            end
            dont_allow(Scratch).new
          end

          it('leaves the job folder where it is') { sut.call }
        end

        context 'when the job needs a word' do
          before do
            stub(Claude::Job::State).read(job_path) do
              job_state.merge('needs' => 'answer')
            end
            dont_allow(Scratch).new
          end

          it('leaves the job folder where it is') { sut.call }
        end

        context 'when a tool is in flight' do
          before do
            stub(Claude::Job::State).read(job_path) do
              job_state.merge('inFlight' => { 'kinds' => ['local_agent'] })
            end
            dont_allow(Scratch).new
          end

          it('leaves the job folder where it is') { sut.call }
        end

        context 'when no job folder has the session' do
          before do
            stub(Claude::Job::Find).session(session) { nil }
            dont_allow(Scratch).new
          end

          it('does nothing') { sut.call }
        end

        context 'when the move fails' do
          let(:go) { sut.call }

          before do
            stub(parked).save
            stub(Scratch).new(job) { raise SystemCallError, 'denied' }
          end

          it('raises Failed') do
            expect { go }.to raise_error(Claude::Failure::Failed)
          end
        end
      end
    end
  end
end
