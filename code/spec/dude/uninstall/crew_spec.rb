require_relative '../../spec_helper'
require 'dude/uninstall/crew'

module Dude
  class Uninstall
    class Crew
      describe Crew do
        let(:sut) { described_class.new(notes, roster, sweep, disk, stay) }
        let(:notes) { [] }
        let(:roster) { Object.new }
        let(:sweep) { Object.new }
        let(:disk) { Object.new }
        let(:stay) { Object.new }
        let(:rows) { { 'ann' => { 'home' => '/h/ann' }, 'bob' => bob } }
        let(:bob) { { 'home' => '/h/bob' } }
        let(:bob_home) { '/h/bob' }
        let(:gone) { sut.run }
        let(:linked) { false }
        let(:absent) { [] }
        let(:reasons) { {} }

        before do
          stub(roster).rows { rows }
          stub(disk).linked? { linked }
          stub(disk).absent? { absent.include?(_1) }
          stub(stay).reason('ann', '/h/ann', rows) { reasons[%w[ann /h/ann]] }
          stub(stay).reason('bob', bob_home, rows) do
            reasons[['bob', bob_home]]
          end
        end

        describe '#run' do
          let(:swept) do
            { 'ann' => { 'home' => '/h/ann' }, 'bob' => { 'home' => '/h/bob' } }
          end

          context 'with two dudes that move' do
            before do
              mock(disk).move('ann', '/h/ann').ordered { true }
              mock(disk).move('bob', '/h/bob').ordered { true }
              mock(sweep).run(rows, swept).ordered
              mock(disk).tidy.ordered
              gone
            end

            it('moves each home, sweeps, tidies') do
              expect(gone).to eq(%w[ann bob])
            end

            it('has no note') { expect(notes).to eq([]) }
          end

          context 'when a dude must stay' do
            let(:reasons) { { %w[bob /h/bob] => 'runs now' } }
            let(:swept) { { 'ann' => { 'home' => '/h/ann' } } }

            before do
              mock(disk).move('ann', '/h/ann').ordered { true }
              mock(sweep).run(rows, swept).ordered
              mock(disk).tidy.ordered
              gone
            end

            it('names its home') { expect(notes).to eq(['/h/bob (runs now)']) }

            it('moves and sweeps only the other') do
              expect(gone).to eq(['ann'])
            end
          end

          context 'when a home cannot move' do
            let(:swept) { { 'ann' => { 'home' => '/h/ann' } } }

            before do
              mock(disk).move('ann', '/h/ann').ordered { true }
              mock(disk).move('bob', '/h/bob').ordered { false }
              mock(sweep).run(rows, swept).ordered
              mock(disk).tidy.ordered
              gone
            end

            it('names it') { expect(notes).to eq(['/h/bob (cannot move)']) }

            it('keeps its row') { expect(gone).to eq(['ann']) }
          end

          context 'when a home is gone already' do
            let(:absent) { ['/h/bob'] }
            let(:reasons) { { %w[bob /h/bob] => 'not a folder' } }

            before do
              mock(disk).move('ann', '/h/ann').ordered { true }
              mock(sweep).run(rows, swept).ordered
              mock(disk).tidy.ordered
              gone
            end

            it('counts a gone home as gone') { expect(gone).to eq(%w[ann bob]) }

            it('has no note for a gone home') { expect(notes).to eq([]) }
          end

          context 'when two rows share a home that is gone' do
            let(:absent) { ['/h/ann'] }
            let(:bob) { { 'home' => '/h/ann' } }
            let(:swept) do
              {
                'ann' => { 'home' => '/h/ann' },
                'bob' => { 'home' => '/h/ann' }
              }
            end

            before do
              mock(sweep).run(rows, swept).ordered
              mock(disk).tidy.ordered
              gone
            end

            it('counts both as gone') { expect(gone).to eq(%w[ann bob]) }
          end

          context 'with a row that is no hash' do
            let(:bob) { 1 }
            let(:bob_home) { '' }
            let(:reasons) { { ['bob', ''] => 'no home' } }
            let(:swept) { { 'ann' => { 'home' => '/h/ann' } } }

            before do
              mock(disk).move('ann', '/h/ann').ordered { true }
              mock(sweep).run(rows, swept).ordered
              mock(disk).tidy.ordered
              gone
            end

            it('gives an empty home') { expect(notes).to eq([' (no home)']) }

            context 'with a hash that has no home' do
              let(:bob) { {} }

              it('gives an empty home too') do
                expect(notes).to eq([' (no home)'])
              end
            end
          end
        end

        context 'with no rows' do
          let(:rows) { {} }

          before do
            mock(sweep).run({}, {})
            mock(disk).tidy
            dont_allow(stay).reason
          end

          it('asks nobody who must stay') { expect(gone).to eq([]) }

          context 'with its own stay' do
            let(:sut) { described_class.new(notes, roster, sweep, disk) }

            before { dont_allow(Live).rows }

            it('does not ask claude') { expect(gone).to eq([]) }
          end
        end

        context 'with a roster that cannot be read' do
          let(:rows) { nil }

          before do
            mock(sweep).run({}, {})
            mock(disk).tidy
          end

          it('sweeps with no rows') { expect(gone).to eq([]) }
        end

        context 'when the stay is left out' do
          let(:sut) { described_class.new(notes, roster, sweep, disk) }
          let(:reasons) { { %w[bob /h/bob] => 'runs now' } }
          let(:said) { ['/h/bob (runs now)'] }

          before do
            mock(Stay).new { stay }
            mock(disk).move('ann', '/h/ann') { true }
            mock(sweep).run(rows, { 'ann' => { 'home' => '/h/ann' } })
            mock(disk).tidy
            dont_allow(Live).rows
          end

          it('takes the stay class') { expect(gone).to eq(['ann']) }

          it('names who stays') { expect { gone }.to change { notes }.to(said) }
        end

        context 'when the dudes folder is a link' do
          let(:linked) { true }
          let(:named) { ['dudes', 'dude/roster.json'] }

          before do
            mock(roster).stop([], []) { ['dude/roster.json'] }
            dont_allow(sweep).run
            dont_allow(disk).tidy
          end

          it('has nobody gone') { expect(gone).to eq([]) }

          it('touches nothing') { expect(gone).to eq([]) }

          it('names the link') { expect { gone }.to change { notes }.to(named) }
        end

        describe '.at' do
          let(:sut) { described_class.at('/h', '/f', '/d', notes) }
          let(:reasons) { { %w[bob /h/bob] => 'runs now' } }
          let(:said) { ['/h/bob (runs now)'] }

          before do
            stub(RosterFile).new('/h', '/f') { roster }
            stub(Disk).new('/h', '/f') { disk }
            stub(Stay).new { stay }
            stub(Sweep)
              .new('/h', '/f', '/d', notes, roster) do
                _4.equal?(notes) && sweep
              end
            mock(disk).move('ann', '/h/ann') { true }
            mock(sweep).run(rows, { 'ann' => { 'home' => '/h/ann' } })
            mock(disk).tidy
          end

          it('gives the one that went') { expect(gone).to eq(['ann']) }

          it('tells who stays') { expect { gone }.to change { notes }.to(said) }
        end
      end
    end
  end
end
