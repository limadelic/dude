require_relative '../../../../lib/dude/env'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/resume/job_state'

module Dude
  module Dudes
    module Resume
      describe JobState do
        let(:session) { '1f23195b-1111-4222-8333-444455556666' }
        let(:home) { '/fixture' }
        let(:own_path) { "#{home}/.claude/jobs/1f23195b/state.json" }
        let(:job_path) { "#{home}/.claude/jobs/1a2b3c4d/state.json" }
        let(:resume_path) { "#{home}/.claude/jobs/9f8e7d6c/state.json" }
        let(:id_found) { nil }
        let(:resume_found) { nil }
        let(:flags) { ['--name', 'robin'] }
        let(:json) { JSON.generate('respawnFlags' => flags) }
        let(:present) { false }
        let(:finder) { Object.new }
        let(:sut) { described_class.new(session, finder: finder) }

        before do
          stub(Env).home.with_no_args { home }
          stub(finder).session(session) { id_found || resume_found }
          stub(Files).file?(own_path) { present }
        end

        context 'when the job has respawn flags' do
          let(:id_found) { job_path }

          before { stub(Files).text(job_path) { json } }

          it('gives the flags of the job') { expect(sut.flags).to eq(flags) }
        end

        context 'when the job has no respawn flags' do
          let(:id_found) { job_path }
          let(:json) { '{}' }

          before { stub(Files).text(job_path) { json } }

          it('gives no flags') { expect(sut.flags).to be_nil }
        end

        context 'when the respawn flags are null' do
          let(:id_found) { job_path }
          let(:json) { '{"respawnFlags":null}' }

          before { stub(Files).text(job_path) { json } }

          it('gives an empty list') { expect(sut.flags).to eq([]) }
        end

        context 'when the job file is not json' do
          let(:id_found) { job_path }
          let(:json) { '{ broken' }

          before { stub(Files).text(job_path) { json } }

          it('gives no flags') { expect(sut.flags).to be_nil }
        end

        context 'when the job file cannot be read' do
          let(:id_found) { job_path }

          before { stub(Files).text(job_path) { nil } }

          it('gives no flags') { expect(sut.flags).to be_nil }
        end

        context 'when no job is found by session id' do
          let(:resume_found) { resume_path }
          let(:flags) { ['--permission-mode', 'plan'] }

          before { stub(Files).text(resume_path) { json } }

          it('gives the flags of the resume job') do
            expect(sut.flags).to eq(flags)
          end
        end

        context 'when the own job and the resume job have flags' do
          let(:id_found) { job_path }
          let(:resume_found) { resume_path }
          let(:resume_json) do
            JSON.generate('respawnFlags' => ['--model', 'opus'])
          end

          before do
            stub(Files).text(job_path) { json }
            stub(Files).text(resume_path) { resume_json }
          end

          it('takes the own job flags first') { expect(sut.flags).to eq(flags) }
        end

        context 'when no job is found' do
          it('gives no flags') { expect(sut.flags).to be_nil }
        end

        context 'when no job is found and the own job file is broken' do
          let(:present) { true }
          let(:json) { '{ broken' }

          before { stub(Files).text(own_path) { json } }

          it('is broken') { expect(sut.broken?).to be(true) }
        end

        context 'when no job is found and the own job file is fine' do
          let(:present) { true }

          before { stub(Files).text(own_path) { json } }

          it('is not broken') { expect(sut.broken?).to be(false) }
        end

        context 'when no job is found and there is no own job file' do
          it('is not broken') { expect(sut.broken?).to be(false) }
        end

        context 'when no job is found and the own job file cannot be read' do
          let(:present) { true }

          before { stub(Files).text(own_path) { nil } }

          it('is broken when unreadable') { expect(sut.broken?).to be(true) }
        end

        context 'when a job is found and the own job file is broken' do
          let(:id_found) { job_path }
          let(:present) { true }
          let(:json) { '{ broken' }

          it('is not broken') { expect(sut.broken?).to be(false) }
        end

        context 'when it is made with a session and no finder' do
          let(:no_finder) { described_class.new(session) }

          before do
            stub(Job).find_class { finder }
            mock(finder).session(session) { job_path }
            stub(Files).text(job_path) { json }
          end

          it('finds the job with Job::Find') do
            expect(no_finder.flags).to eq(flags)
          end
        end
      end
    end
  end
end
