require_relative '../spec_helper'
require_relative '../../lib/dude/transcript/dude_usage'

describe Dude::Transcript::DudeUsage do
  include RR::DSL

  let(:cache) do
    double.tap do |d|
      stub(d).cost(window, 'session_a') { 6 }
      stub(d).cost(window, 'session_b') { 2 }
      stub(d).cost(window, 'session_c') { 1 }
      stub(d).cost(window, 'session_other') { 5 }
    end
  end

  let(:sessions_to_dudes) do
    {
      'session_a' => 'dude_a',
      'session_b' => 'silo_b',
      'session_c' => 'silo_c',
      'session_other' => nil
    }
  end

  let(:window) { '5h' }

  let(:sut) { described_class.new(cache, sessions_to_dudes, window) }

  describe '#cost' do
    it 'returns cost for a dude' do
      expect(sut.cost('dude_a')).to eq(6)
    end

    it 'sums costs for multiple sessions in same dude' do
      stub(cache).cost(window, 'session_a2') { 3 }
      sessions_to_dudes['session_a2'] = 'dude_a'

      sut_new = described_class.new(cache, sessions_to_dudes, window)
      expect(sut_new.cost('dude_a')).to eq(9)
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

    context 'when only one dude is active' do
      let(:sessions_to_dudes) do
        { 'session_a' => 'dude_a' }
      end

      let(:cache) do
        double.tap do |d|
          stub(d).cost(window, 'session_a') { 6 }
        end
      end

      it 'returns 1' do
        expect(sut.active_count).to eq(1)
      end
    end

    context 'when no dudes have spend' do
      let(:sessions_to_dudes) do
        { 'session_a' => 'dude_a' }
      end

      let(:cache) do
        double.tap do |d|
          stub(d).cost(window, 'session_a') { 0 }
        end
      end

      it 'returns 0' do
        expect(sut.active_count).to eq(0)
      end
    end
  end

  describe '#ratio' do
    it 'returns dude cost divided by average active cost' do
      expect(sut.ratio('dude_a')).to eq(2.0)
    end

    it 'calculates ratio as 1.0 for average-cost dude' do
      expect(sut.ratio('silo_b')).to be_within(0.001).of(0.667)
    end

    it 'returns nil when dude_id is nil' do
      expect(sut.ratio(nil)).to be_nil
    end

    context 'when active_count is 0' do
      let(:sessions_to_dudes) do
        { 'session_a' => 'dude_a' }
      end

      let(:cache) do
        double.tap do |d|
          stub(d).cost(window, 'session_a') { 0 }
        end
      end

      it 'returns nil' do
        expect(sut.ratio('dude_a')).to be_nil
      end
    end

    context 'when only one dude is active' do
      let(:sessions_to_dudes) do
        { 'session_a' => 'dude_a' }
      end

      let(:cache) do
        double.tap do |d|
          stub(d).cost(window, 'session_a') { 6 }
        end
      end

      it 'returns 1.0 (dude equals average)' do
        expect(sut.ratio('dude_a')).to eq(1.0)
      end
    end

    it 'returns nil for unknown dude' do
      expect(sut.ratio('unknown')).to be_nil
    end

    context 'when a dude has a second session' do
      before do
        stub(cache).cost(window, 'session_a2') { 3 }
        sessions_to_dudes['session_a2'] = 'dude_a'
      end

      it 'adds up the sessions of a dude' do
        expect(sut.ratio('dude_a')).to eq(2.25)
      end
    end

    context 'when a session has no cost' do
      before do
        stub(cache).cost(window, 'session_z') { 0 }
        sessions_to_dudes['session_z'] = 'dude_z'
      end

      it 'averages over the dudes with spend, not every session' do
        expect(sut.ratio('dude_a')).to eq(2.0)
      end
    end
  end
end
