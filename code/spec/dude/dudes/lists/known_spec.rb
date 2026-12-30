require 'spec_helper'
require 'dude/dudes/lists/known'

module Dude
  module Dudes
    module Lists
      describe Known do
        let(:registry) { Object.new }
        let(:parked_list) { Object.new }
        let(:agents) { Object.new }
        let(:off) { Object.new }
        let(:off_ids) { [] }
        let(:known) { described_class.new(registry, off) }
        let(:rows) { [] }
        let(:parked_names) { {} }
        let(:roster_names) { [] }
        let(:dropped) { [] }
        let(:removed_rows) { {} }

        before do
          stub(Sleep::Parked).new.with_no_args { parked_list }
          stub(parked_list).read { parked_names }
          stub(Claude::Agents).new { agents }
          stub(agents).rows('--all') { rows }
          stub(registry).known { roster_names }
          stub(registry).removed { dropped }
          stub(registry).removed_rows { removed_rows }
          stub(off).off? { |id| off_ids.include?(id) }
        end

        context 'with an open session that is off the list' do
          let(:rows) { [{ 'name' => 'dude', 'sessionId' => 'x' }] }
          let(:off_ids) { ['x'] }

          it('leaves out its name') { expect(known.names).to eq([]) }
        end

        context 'with a session that has no name' do
          let(:rows) { [{ 'name' => 'dude' }, { 'sessionId' => 'x' }] }

          it('skips a nameless session') { expect(known.names).to eq(%w[dude]) }
        end

        context 'with a name only the parked list has' do
          let(:parked_names) { { 'napper' => {} } }

          it('keeps parked names') { expect(known.names).to eq(%w[napper]) }
        end

        context 'with a removed name' do
          let(:roster_names) { ['dude'] }
          let(:dropped) { ['dude'] }
          let(:removed_rows) { { 'dude' => { 'id' => 'own' } } }

          context 'when another live session has the name' do
            let(:rows) do
              [{ 'name' => 'dude', 'sessionId' => 'other', 'state' => 'idle' }]
            end

            it('keeps the name in the names') do
              expect(known.names).to eq(%w[dude])
            end

            it('keeps the name in the pool') do
              expect(known.pool).to eq(%w[dude])
            end
          end

          context 'when only his own job has the name, busy' do
            let(:rows) do
              [{ 'name' => 'dude', 'sessionId' => 'own', 'state' => 'busy' }]
            end

            it('leaves out a busy own job') { expect(known.pool).to eq([]) }
          end

          context 'when only his own job has the name, stopped' do
            let(:rows) do
              [{ 'name' => 'dude', 'sessionId' => 'own', 'state' => 'stopped' }]
            end

            it('leaves out a stopped own job') { expect(known.pool).to eq([]) }
          end

          context 'when another session has the name but is stopped' do
            let(:rows) do
              [
                {
                  'name' => 'dude', 'sessionId' => 'other', 'state' => 'stopped'
                }
              ]
            end

            it('leaves out a stopped other job') do
              expect(known.pool).to eq([])
            end
          end

          context 'when no live session has the name' do
            it('leaves out a name with no live job') do
              expect(known.pool).to eq([])
            end
          end
        end
      end
    end
  end
end
