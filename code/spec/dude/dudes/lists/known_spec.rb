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

        context 'with a name only the registry has' do
          let(:roster_names) { ['sage'] }

          it('keeps registry names') { expect(known.names).to eq(%w[sage]) }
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

            it('keeps it in names') { expect(known.names).to eq(%w[dude]) }
            it('hides it') { expect(known.hidden).to eq(%w[dude]) }
          end
        end

        describe '#dudes' do
          let(:roster) do
            { 'plain' => {}, 'plain ⑂ trill' => { 'fork' => 'plain' } }
          end

          before { stub(registry).roster { roster } }

          it('leaves out forks') { expect(known.dudes).to eq(%w[plain]) }
        end

        describe '#answers?' do
          let(:roster) { { 'lark ⑂ trill' => {} } }
          let(:rows) { [{ 'name' => 'sage', 'sessionId' => 'x' }] }

          before { stub(registry).roster { roster } }

          it('answers a short') { expect(known.answers?('trill')).to be true }
          it('answers a live') { expect(known.answers?('sage')).to be true }
        end

        describe '#dude?' do
          let(:roster) { {} }

          before { stub(registry).roster { roster } }

          context 'with a roster row' do
            let(:roster) { { 'dude' => {} } }

            it('is a dude') { expect(known.dude?('dude')).to be true }
          end

          context 'with a roster row and claude missing' do
            let(:roster) { { 'dude' => {} } }

            before do
              stub(Claude::Agents).new { raise described_class::Missing }
            end

            it('is still a dude') { expect(known.dude?('dude')).to be true }
          end

          context 'with a live session and no row' do
            let(:rows) { [{ 'name' => 'sage', 'sessionId' => 'x' }] }

            it('is a dude') { expect(known.dude?('sage')).to be true }
          end

          context 'with no row and no live session' do
            it('is no dude') { expect(known.dude?('sage')).to be false }
          end

          context 'with no row and claude missing' do
            before do
              stub(Claude::Agents).new { raise described_class::Missing }
            end

            it('is no dude') { expect(known.dude?('sage')).to be false }
          end
        end
      end
    end
  end
end
