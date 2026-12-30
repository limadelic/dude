require_relative '../../../spec_helper'
require 'dude/dudes/sleep/route'

module Dude
  module Dudes
    module Sleep
      describe Route do
        let(:failed) { Claude::Failure::Failed }
        let(:agents) { Object.new }
        let(:session) { 'roster-session' }
        let(:sut) { described_class.new('walter', session, agents) }
        let(:live) { [] }
        let(:all_rows) { [] }
        let(:job) do
          {
            'name' => 'walter', 'sessionId' => 'other', 'id' => 's1',
            'cwd' => '/fixture/job', 'state' => 'stopped'
          }
        end

        before do
          stub(agents).rows { live }
          stub(agents).rows('--all') { all_rows }
        end

        describe '#live' do
          context 'when the name has another session' do
            let(:live) { [{ 'name' => 'walter', 'sessionId' => 'other' }] }

            it('finds the live row by name') do
              expect(sut.live).to eq live.first
            end
          end

          context 'when the session has another name' do
            let(:live) { [{ 'name' => 'donny', 'sessionId' => session }] }

            it('finds the row by session') { expect(sut.live).to eq live.first }
          end

          context 'when no row is live' do
            it('finds no live row') { expect(sut.live).to be_nil }
          end
        end

        describe '#stopped' do
          context 'when the name has another session' do
            let(:all_rows) { [job] }

            it('finds the stopped row by name') do
              expect(sut.stopped).to eq job
            end
          end

          context 'when two rows have the name' do
            let(:mine) { job.merge('sessionId' => session, 'id' => 's2') }
            let(:all_rows) { [job, mine] }

            it('finds the row of the session') do
              expect(sut.stopped).to eq mine
            end
          end

          context 'when two rows have the name and none the session' do
            let(:all_rows) { [job, job.merge('id' => 's2')] }
            let(:ids) { 'walter has 2 sessions: s1, s2' }

            it('raises both ids') do
              expect { sut.stopped }.to raise_error(failed, ids)
            end
          end

          context 'when the row has no id' do
            let(:all_rows) { [job.except('id')] }

            it('finds no row without an id') { expect(sut.stopped).to be_nil }
          end

          context 'when the row is of another dude' do
            let(:all_rows) { [job.merge('name' => 'donny')] }

            it('finds no row of another dude') { expect(sut.stopped).to be_nil }
          end
        end

        context 'when no agents are given' do
          let(:sut) { described_class.new('walter', session) }
          let(:live) { [{ 'name' => 'walter', 'sessionId' => 'other' }] }

          before { mock(Claude::Agents).new.with_no_args { agents } }

          it('asks the loops for the rows') do
            expect(sut.live).to eq live.first
          end
        end
      end
    end
  end
end
