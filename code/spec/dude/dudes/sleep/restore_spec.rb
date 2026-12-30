require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/restore'

module Dude
  module Dudes
    module Sleep
      describe Restore do
        subject(:result) { sut.call }

        let(:sut) { described_class.new('robin', job, parked) }
        let(:parked) { Object.new }
        let(:rows) { { 'robin' => row } }
        let(:job) { '1a2b3c4d' }
        let(:row) do
          { 'id' => '5e6f7a8b', 'color' => 'green', 'job' => '5e6f7a8b' }
        end
        let(:keep) { Object.new }
        let(:scratch) { Object.new }
        let(:state_path) { '/fixture/.claude/jobs/1a2b3c4d/state.json' }

        before do
          stub(Env).home { '/fixture' }
          stub(parked).read { rows }
          stub(Files).exist?(state_path) { true }
        end

        context 'when the state file is there' do
          before do
            mock(Run::Keep).new(state_path) { keep }
            stub(keep).restore
            stub(Scratch).new(anything) { scratch }
            stub(scratch).restore
            mock(keep).restore(row)
            mock(parked).forget('robin') { :forgot }
          end

          it('restores the keys, then forgets') do
            expect(result).to be(:forgot)
          end
        end

        context 'when the row has a job whose scratch folder waits' do
          before do
            stub(Run::Keep).new(state_path) { keep }
            stub(keep).restore
            mock(Scratch).new('5e6f7a8b') { scratch }
            mock(scratch).restore(job)
            mock(parked).forget('robin') { :forgot }
          end

          it('moves the scratch into the job') { expect(result).to be(:forgot) }
        end

        context 'when the row has no job' do
          let(:row) { { 'id' => '5e6f7a8b', 'color' => 'green' } }

          before do
            stub(Run::Keep).new(state_path) { keep }
            stub(keep).restore
            dont_allow(Scratch).new(nil)
            mock(parked).forget('robin') { :forgot }
          end

          it('forgets the row and moves no scratch') do
            expect(result).to be(:forgot)
          end
        end

        context 'when the job has no state file, and the row stays' do
          let(:message) { 'the session did not start' }

          before do
            stub(Files).exist?(state_path) { false }
            dont_allow(Run::Keep).new
            dont_allow(parked).forget
          end

          it('raises no state') do
            expect { result }.to raise_error(Claude::Failure::NoState, message)
          end
        end

        context 'when the dude has no parked row' do
          let(:rows) { {} }

          before do
            dont_allow(Run::Keep).new
            mock(parked).forget('robin') { :forgot }
          end

          it('keeps no state, then forgets') { expect(result).to be(:forgot) }
        end
      end
    end
  end
end
