require_relative '../../../../lib/dude/env'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/resume/skip_flag'

module Dude
  module Dudes
    module Resume
      describe SkipFlag do
        let(:session) { '1f23195b-1111-4222-8333-444455556666' }
        let(:skip) { '--dangerously-skip-permissions' }
        let(:bypass) { 'bypassPermissions' }
        let(:broken) { false }
        let(:flags) { nil }
        let(:mode) { 'default' }
        let(:job) do
          Object.new.tap do |state|
            stub(state).broken? { broken }
            stub(state).flags { flags }
          end
        end
        let(:log) { Object.new.tap { |read| stub(read).mode { mode } } }
        let(:sut) { described_class.new(session, job: job, log: log) }

        context 'when there is no session and its job has the skip flag' do
          let(:flags) { [skip] }
          let(:sut) { described_class.new(nil, job: job, log: log) }

          it('gives no flag') { expect(sut.call).to eq([]) }
        end

        context 'when its own job file is broken' do
          let(:broken) { true }
          let(:mode) { bypass }

          before { dont_allow(job).flags }

          it('does not read the job flags') { expect(sut.call).to eq([]) }
        end

        context(
          'when its own job file is broken and the transcript says bypass'
        ) do
          let(:broken) { true }
          let(:mode) { bypass }

          before { dont_allow(log).mode }

          it('does not ask the transcript') { expect(sut.call).to eq([]) }
        end

        context 'when its job has the skip flag' do
          let(:flags) { [skip] }

          it('gives the skip flag') { expect(sut.call).to eq([skip]) }
        end

        context 'when its job has the mode as two words' do
          let(:flags) { ['--permission-mode', bypass] }

          it('gives the skip flag') { expect(sut.call).to eq([skip]) }
        end

        context 'when its job has the mode with equals' do
          let(:flags) { ["--permission-mode=#{bypass}"] }

          it('gives the skip flag') { expect(sut.call).to eq([skip]) }
        end

        {
          'another mode' => ['--permission-mode', 'acceptEdits'],
          'no mode' => ['--name', 'robin']
        }.each do |name, words|
          context "when its job has #{name} and the transcript says bypass" do
            let(:flags) { words }
            let(:mode) { bypass }

            before { dont_allow(log).mode }

            it('gives no flag') { expect(sut.call).to eq([]) }
          end
        end

        context 'when its job has no flags and the transcript says bypass' do
          let(:mode) { bypass }

          it('gives the skip flag') { expect(sut.call).to eq([skip]) }
        end

        context(
          'when its job has an empty list and the transcript says bypass'
        ) do
          let(:flags) { [] }
          let(:mode) { bypass }

          it('gives no flag') { expect(sut.call).to eq([]) }
        end

        context 'when its job has no flags and the transcript says default' do
          it('gives no flag') { expect(sut.call).to eq([]) }
        end

        context 'when its job has no flags and the transcript has no mode' do
          let(:mode) { nil }

          it('gives no flag') { expect(sut.call).to eq([]) }
        end

        context 'when it is made from a session and no job' do
          before { mock(JobState).new(session) { job } }

          it('takes its job from the session') { described_class.new(session) }
        end

        context 'when it is made from a session and no transcript' do
          before { mock(TranscriptMode).new(session) { log } }

          it('takes its transcript from the session') do
            described_class.new(session)
          end
        end
      end
    end
  end
end
