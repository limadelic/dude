require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/lists/twin_groups'

module Dude
  module Dudes
    module Lists
      describe TwinGroups do
        def row(id, name = 'finch', cwd = '/fig')
          {
            'name' => name, 'sessionId' => id, 'pid' => 1, 'state' => 'idle',
            'status' => 'idle', 'cwd' => cwd, 'startedAt' => 1_796_000_000_000
          }
        end

        def groups(rows, jobs = []) = described_class.new(rows, jobs).call

        def names(found) = found.map { _1[:name] }

        def ids(found)
          found.map { _1[:sessions].map { |it| it['sessionId'] } }
        end

        def colors(jobs)
          found = groups([row('one'), row('two')], jobs)
          found[0][:sessions].map { _1['color'] }
        end

        def lead(extra)
          groups([row('one').merge(extra), row('two')])[0][:sessions][0]
        end

        it 'names the twins with the one name' do
          expect(names(groups([row('one'), row('two')]))).to eq ['finch']
        end

        it 'lists both sessions of the name in order' do
          expect(ids(groups([row('one'), row('two')]))).to eq [%w[one two]]
        end

        let(:red_job) { [{ sessionId: 'two', color: 'red' }] }

        it 'gives each twin the color of its job' do
          expect(colors(red_job)).to eq [nil, 'red']
        end

        context 'with a job found by its resume session' do
          let(:jobs) do
            [{ sessionId: 'old', resumeSessionId: 'two', color: 'red' }]
          end

          it('gives the color of the job') do
            expect(colors(jobs)).to eq [nil, 'red']
          end
        end

        it 'has no twins for one session in two rows' do
          expect(groups([row('one'), row('one')])).to eq []
        end

        it 'has no twins for a single session' do
          expect(groups([row('one')])).to eq []
        end

        it 'has no twins for a fork and its dude' do
          expect(groups([row('one'), row('two', 'finch ⑂ tern')])).to eq []
        end

        let(:spaced) { [row('one'), row('two', ' finch ')] }

        it 'groups a name with spaces at its ends with its twin' do
          expect(ids(groups(spaced))).to eq [%w[one two]]
        end

        it 'groups two sessions with no name under an empty name' do
          expect(names(groups([row('one', nil), row('two', nil)]))).to eq ['']
        end

        it 'keeps the pid of a session' do
          expect(lead('pid' => 7)).to include('pid' => 7)
        end

        it 'holds the whole row of a session with its color' do
          expect(lead({})).to eq row('one').merge('color' => nil)
        end

        it 'drops a key that is not listed' do
          expect(lead('extra' => 1)).not_to have_key('extra')
        end
      end
    end
  end
end
