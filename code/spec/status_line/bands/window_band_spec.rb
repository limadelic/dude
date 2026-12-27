require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/bands/window_band'

describe Dude::StatusLine::Bands::WindowBand do
  include RR::DSL

  let(:sut) do
    described_class.new(
      session_data, window: '5h', cache: cache, registry: registry,
      staleness: staleness
    )
  end
  let(:session_data) { { 'session_name' => 'walter' } }
  let(:cache) { Object.new }
  let(:registry) { Object.new }
  let(:staleness) { Object.new }
  let(:stale) { false }
  let(:roster) do
    {
      'walter' => { 'id' => 'walter-id' },
      'donny' => { 'id' => 'donny-id' },
      'maude' => { 'id' => 'maude-id' }
    }
  end
  let(:costs) { { 'walter-id' => 30, 'donny-id' => 10, 'maude-id' => 5 } }

  before do
    stub(staleness).stale? { stale }
    stub(registry).roster { roster }
    stub(registry).dude_id { |name| roster.dig(name, 'id') }
    stub(cache).session_ids { costs.keys }
    stub(cache).cost('5h', anything) { |_, id| costs[id] }
  end

  describe '#call' do
    context 'when the cache is stale' do
      let(:stale) { true }

      before do
        stub(Process).spawn { raise SpawnGuardError, 'scanner started' }
      end

      it('has no color') { expect(sut.call).to be_nil }

      it('starts no scanner process') { sut.call }
    end

    context 'when the dude spends nothing' do
      let(:costs) do
        { 'walter-id' => 0, 'donny-id' => 10, 'maude-id' => 10 }
      end

      it('has no color') { expect(sut.call).to be_nil }
    end

    context 'when the staleness check raises' do
      let(:stale) { raise StandardError, 'cache check failed' }

      it('has no color') { expect(sut.call).to be_nil }
    end

    context 'with the default registry' do
      let(:sut) do
        described_class.new(
          session_data, window: '5h', cache: cache, staleness: staleness
        )
      end

      before do
        mock(Dude::Transcript::DudeRegistry).new { registry }
        mock(registry).load
      end

      it('makes and loads the roster') { sut.call }
    end

    context 'with the default cache' do
      let(:sut) do
        described_class.new(
          session_data, window: '5h', registry: registry, staleness: staleness
        )
      end
      let(:store) { Object.new }

      before do
        mock(Dude::Transcript::Tally::CacheStore).new { store }
        mock(store).load(anything) { cache }
      end

      it('loads the cache it makes') { sut.call }
    end
  end

  describe '#dude_list_data' do
    context 'when the cache is warm' do
      it('has the registry') { expect(sut.dude_list_data.last).to be(registry) }

      it('has the same usage each time') do
        expect(sut.dude_list_data.first).to be(sut.dude_list_data.first)
      end
    end

    context 'when the cache is stale' do
      let(:stale) { true }

      it('has no list') { expect(sut.dude_list_data).to be_nil }
    end

    context 'when the staleness check raises' do
      let(:stale) { raise StandardError, 'cache check failed' }

      it('has no list') { expect(sut.dude_list_data).to be_nil }
    end
  end
end
