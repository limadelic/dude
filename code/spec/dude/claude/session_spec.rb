require_relative '../../spec_helper'
require_relative '../../../lib/dude/claude/session'

module Dude
  module Claude
    describe Session do
      let(:sut) { described_class.new(id, claude) }
      let(:id) { '11111111-2222-3333-4444-555555555555' }
      let(:claude) { '/fixture/.claude' }
      let(:session_file) { "#{claude}/sessions/101.json" }
      let(:job_file) { "#{claude}/jobs/11111111/state.json" }
      let(:session_row) { { 'sessionId' => id, 'name' => 'silo' } }
      let(:job_row) { { 'name' => 'job' } }
      let(:disk) { { session_file => session_row, job_file => job_row } }

      before do
        stub(Files).glob("#{claude}/sessions/*.json") { [session_file] }
        stub(Files).read(anything) do |path|
          raise Files::Gone unless disk.key?(path)

          JSON.generate(disk[path])
        end
      end

      describe '.current' do
        before do
          stub(Env).session { id }
          stub(Env).home { '/fixture' }
        end

        it 'takes the name of the session of the env id' do
          expect(described_class.current.name).to eq('silo')
        end
      end

      describe '#rows' do
        it('takes the session files') { expect(sut.rows).to eq([session_row]) }

        context 'when a session file is not an object' do
          let(:session_row) { [] }

          it('takes no rows') { expect(sut.rows).to eq([]) }
        end
      end

      describe '#live?' do
        it 'is true when a session file holds this session id' do
          expect(sut.live?).to be true
        end

        context 'when no session file holds this session id' do
          let(:session_row) { { 'sessionId' => 'other' } }

          it 'is false' do
            expect(sut.live?).to be false
          end
        end
      end

      describe '#name' do
        it 'takes the name of the session file with this session id' do
          expect(sut.name).to eq('silo')
        end

        context 'when no session file holds this session id' do
          let(:session_row) { { 'sessionId' => 'other', 'name' => 'silo' } }

          it 'takes the name of the job state' do
            expect(sut.name).to eq('job')
          end
        end

        context 'when the session file has no name yet' do
          let(:session_row) { { 'sessionId' => id } }

          it 'takes the name of the job state' do
            expect(sut.name).to eq('job')
          end
        end

        context 'when the job state has only a name flag' do
          let(:session_row) { { 'sessionId' => 'other' } }
          let(:job_row) {
            { 'respawnFlags' => ['--settings', '{}', '--name', 'sup'] }
          }

          it 'takes the name after the name flag' do
            expect(sut.name).to eq('sup')
          end
        end

        context 'when the session file cannot be read' do
          before { stub(Files).read(session_file) { raise Files::Refused } }

          it 'takes the name of the job state' do
            expect(sut.name).to eq('job')
          end
        end

        context 'when the session file is a directory' do
          before do
            stub(Files).read(session_file) do
              raise SystemCallError.new('dir', 21)
            end
          end

          it 'takes the name of the job state' do
            expect(sut.name).to eq('job')
          end
        end

        context 'when the session file is not an object' do
          let(:session_row) { [] }

          it 'takes the name of the job state' do
            expect(sut.name).to eq('job')
          end
        end

        context 'when the job state is not an object' do
          let(:session_row) { { 'sessionId' => 'other' } }
          let(:job_row) { [] }

          it 'has no name' do
            expect(sut.name).to be_nil
          end
        end

        context 'when there is no session id' do
          let(:id) { nil }

          it('has no name') { expect(sut.name).to be_nil }
        end

        context 'when neither holds this session id' do
          let(:session_row) { { 'sessionId' => 'other', 'name' => 'silo' } }
          let(:disk) { { session_file => session_row } }

          it 'has no name' do
            expect(sut.name).to be_nil
          end
        end
      end
    end
  end
end
