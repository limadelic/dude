require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/lookup'
require_relative '../../../lib/dude/job/find'
require_relative '../../../lib/dude/job/state'

module Dude
  module Helpers
    describe Lookup do
      let(:sut) { described_class.new(rows) }
      let(:parked) { Object.new }
      let(:finder) { Object.new }
      let(:job_state) { Object.new }
      let(:roster_id) { '11111111-2222-3333-4444-555555555555' }
      let(:other_id) { '66666666-7777-8888-9999-000000000000' }

      before do
        stub(Dudes).parked { parked }
        stub(Job).find_class { finder }
        stub(Job).state { job_state }
      end

      describe '#id' do
        context 'when the dude is live' do
          let(:rows) do
            [{ 'name' => 'wren', 'sessionId' => 'w9', 'pid' => 1 }]
          end

          it 'gives the live session id' do
            expect(sut.id('wren', { 'id' => 'w1' })).to eq 'w9'
          end

          it 'gives the live session id when the roster row has no id' do
            expect(sut.id('wren', {})).to eq 'w9'
          end
        end

        context 'when a live and a dead session have the name' do
          let(:rows) do
            [
              { 'name' => 'wren', 'sessionId' => 'w8' },
              { 'name' => 'wren', 'sessionId' => 'w9', 'pid' => 1 }
            ]
          end

          it 'gives the live session' do
            expect(sut.id('wren', { 'id' => 'w1' })).to eq 'w9'
          end
        end

        context 'when the dude is not live' do
          let(:rows) { [] }

          before { stub(parked).read { { 'wren' => { 'id' => 'o1' } } } }

          it 'gives the id of off.json before the roster id' do
            expect(sut.id('wren', { 'id' => 'w1' })).to eq 'o1'
          end
        end

        context 'when the roster row has no id and the dude is not live' do
          let(:rows) { [] }

          before { stub(parked).read { { 'wren' => { 'id' => 'o1' } } } }

          it 'gives the id of off.json' do
            expect(sut.id('wren', {})).to eq 'o1'
          end
        end

        context 'when off.json has no id and the dude is not live' do
          let(:rows) { [] }

          before do
            stub(parked).read { {} }
            stub(finder).session(anything) { nil }
          end

          it 'gives the roster id' do
            expect(sut.id('wren', { 'id' => 'w1' })).to eq 'w1'
          end
        end

        context 'when the job of the row has a resume session' do
          let(:rows) { [] }

          before do
            stub(parked).read { {} }
            stub(finder).session('w1') { '/jobs/w1/state.json' }
            stub(job_state).read('/jobs/w1/state.json') do
              { 'resumeSessionId' => 'w2' }
            end
          end

          it 'gives the resume session of the job' do
            expect(sut.id('wren', { 'id' => 'w1' })).to eq 'w2'
          end
        end

        context 'when the job of the row has no resume session' do
          let(:rows) { [] }

          before do
            stub(parked).read { {} }
            stub(finder).session('w1') { '/jobs/w1/state.json' }
            stub(job_state).read('/jobs/w1/state.json') { {} }
          end

          it 'gives the id of the row' do
            expect(sut.id('wren', { 'id' => 'w1' })).to eq 'w1'
          end
        end

        context 'when a dead row has the name' do
          let(:rows) { [{ 'name' => 'wren', 'sessionId' => 'w9' }] }

          before { stub(parked).read { { 'wren' => { 'id' => 'o1' } } } }

          it 'gives the off.json id' do
            expect(sut.id('wren', { 'id' => 'w1' })).to eq 'o1'
          end
        end

        context 'when one stopped session has the name and no id is known' do
          let(:rows) { [{ 'name' => 'fern', 'sessionId' => 'f9' }] }

          before do
            stub(parked).read { { 'wren' => { 'id' => 'o1' } } }
            stub(finder).session(anything) { nil }
          end

          it 'gives the stopped session id' do
            expect(sut.id('fern', {})).to eq 'f9'
          end
        end

        context 'when two stopped sessions have the name and no id is known' do
          let(:rows) do
            [
              { 'name' => 'fern', 'sessionId' => 'f8' },
              { 'name' => 'fern', 'sessionId' => 'f9' }
            ]
          end

          before do
            stub(parked).read { { 'wren' => { 'id' => 'o1' } } }
            stub(finder).session(anything) { nil }
          end

          it 'gives nothing' do
            expect(sut.id('fern', {})).to be_nil
          end
        end

        context 'when the row is removed and a stopped session has the name' do
          let(:rows) { [{ 'name' => 'fern', 'sessionId' => 'f9' }] }

          it 'gives nothing' do
            expect(sut.id('fern', { 'removed' => true })).to be_nil
          end
        end

        context 'when the row is removed and a live session has the name' do
          let(:rows) { [{ 'name' => 'wren', 'sessionId' => 'w9', 'pid' => 1 }] }
          let(:row) { { 'id' => 'w1', 'removed' => true } }

          it 'gives the roster id' do
            expect(sut.id('wren', row)).to eq 'w1'
          end
        end

        context 'when two live rows have the name' do
          let(:rows) do
            [
              {
                'name' => 'wren', 'id' => other_id[0, 8],
                'sessionId' => other_id, 'pid' => 1
              },
              {
                'name' => 'wren', 'id' => roster_id[0, 8],
                'sessionId' => roster_id, 'pid' => 2
              }
            ]
          end

          it 'gives the session of the row with the roster id' do
            expect(sut.id('wren', { 'id' => roster_id })).to eq roster_id
          end
        end
      end
    end
  end
end
