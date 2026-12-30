require_relative '../../spec_helper'
require_relative '../../../lib/dude/usage/share'

module Dude
  module Usage
    describe Share do
      let(:cache) do
        Object.new.tap do |d|
          stub(d).cost(window, 'session_a') { 6 }
          stub(d).cost(window, 'session_b') { 2 }
          stub(d).cost(window, 'session_c') { 1 }
          stub(d).cost(window, 'session_other') { 5 }
        end
      end

      let(:owners) do
        {
          'session_a' => 'dude_a',
          'session_b' => 'silo_b',
          'session_c' => 'silo_c',
          'session_other' => nil
        }
      end

      let(:window) { '5h' }

      let(:sut) { described_class.new(cache, owners, window) }

      describe '#dudes' do
        it('gives the dudes') { expect(sut.dudes).to eq(owners.values) }
      end

      describe '#cost' do
        it 'returns cost for a dude' do
          expect(sut.cost('dude_a')).to eq(6)
        end

        it 'returns 0 for unknown dude' do
          expect(sut.cost('unknown')).to eq(0)
        end

        it 'returns cost for nil (other) sessions' do
          expect(sut.cost(nil)).to eq(5)
        end
      end

      describe '#active_count' do
        it 'returns count of dudes with cost > 0, excluding nil' do
          expect(sut.active_count).to eq(3)
        end
      end

      describe '#ratio' do
        it 'returns dude cost divided by average active cost' do
          expect(sut.ratio('dude_a')).to eq(2.0)
        end

        it 'returns cost over average for a dude below average' do
          expect(sut.ratio('silo_b')).to be_within(0.001).of(0.667)
        end

        it 'returns nil when dude_id is nil' do
          expect(sut.ratio(nil)).to be_nil
        end

        it 'returns nil for unknown dude' do
          expect(sut.ratio('unknown')).to be_nil
        end

        context 'when a session has no cost' do
          before do
            stub(cache).cost(window, 'session_z') { 0 }
            owners['session_z'] = 'dude_z'
          end

          it 'averages over the dudes with spend, not every session' do
            expect(sut.ratio('dude_a')).to eq(2.0)
          end
        end
      end

      context 'when dude_a has a second session' do
        before do
          stub(cache).cost(window, 'session_a2') { 3 }
          owners['session_a2'] = 'dude_a'
        end

        describe '#cost' do
          it 'sums costs for multiple sessions in same dude' do
            expect(sut.cost('dude_a')).to eq(9)
          end
        end

        describe '#ratio' do
          it 'adds up the sessions of a dude' do
            expect(sut.ratio('dude_a')).to eq(2.25)
          end
        end
      end

      context 'when only dude_a is active' do
        let(:owners) { { 'session_a' => 'dude_a' } }

        let(:cache) do
          Object.new.tap do |d|
            stub(d).cost(window, 'session_a') { 6 }
          end
        end

        describe '#active_count' do
          it 'returns 1' do
            expect(sut.active_count).to eq(1)
          end
        end

        describe '#ratio' do
          it 'returns 1.0 (dude equals average)' do
            expect(sut.ratio('dude_a')).to eq(1.0)
          end
        end
      end

      context 'when no dudes have spend' do
        let(:owners) { { 'session_a' => 'dude_a' } }

        let(:cache) do
          Object.new.tap do |d|
            stub(d).cost(window, 'session_a') { 0 }
          end
        end

        describe '#active_count' do
          it 'returns 0' do
            expect(sut.active_count).to eq(0)
          end
        end

        describe '#ratio' do
          it 'returns nil' do
            expect(sut.ratio('dude_a')).to be_nil
          end
        end
      end
    end
  end
end
