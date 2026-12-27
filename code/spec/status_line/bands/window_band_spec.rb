require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/bands/window_band'

describe Dude::StatusLine::Bands::WindowBand do
  include RR::DSL

  let(:sut) do
    described_class.new(
      session_data,
      window: '5h',
      cache: cache,
      registry: registry,
      cache_path: cache_path
    )
  end

  let(:session_data) { { 'session_name' => 'test_session' } }
  let(:cache) { Object.new }
  let(:registry) { Object.new }
  let(:cache_path) { '/tmp/cache.json' }

  describe '#call' do
    let(:checker) { Object.new }

    before do
      stub(Dude::Transcript::CacheStalenessChecker).new { checker }
      stub(checker).stale? { true }
    end

    it 'starts no scanner process when cache is stale' do
      stub(Process).spawn { raise SpawnGuardError, 'scanner started' }
      sut.call
    end

    context 'when a band would show' do
      let(:current) { Object.new }
      let(:usage) { Object.new }

      before do
        stub(Dude::Transcript::CurrentDude).new(registry) { current }
        stub(current).call { 'robin' }
        stub(sut).dude_usage { usage }
        stub(usage).active_count { 2 }
        stub(usage).ratio('robin') { 3 }
      end

      it 'returns nil when cache is stale' do
        expect(sut.call).to be_nil
      end
    end
  end

  describe '#dude_list_data' do
    let(:dude_usage_double) { Object.new }
    let(:registry_double) { Object.new }

    before do
      stub(sut).cache_is_stale? { cache_is_stale }
      stub(sut).dude_usage { dude_usage_double }
      stub(sut).dude_registry { registry_double }
    end

    context 'when cache is warm' do
      let(:cache_is_stale) { false }

      it 'returns array with dude_usage and registry' do
        result = sut.dude_list_data
        expect(result).to eq([dude_usage_double, registry_double])
      end
    end

    context 'when cache is cold or stale' do
      let(:cache_is_stale) { true }

      it 'returns nil' do
        expect(sut.dude_list_data).to be_nil
      end
    end

    context 'when error occurs' do
      let(:cache_is_stale) { raise StandardError, 'cache check failed' }

      it 'returns nil' do
        expect(sut.dude_list_data).to be_nil
      end
    end
  end

  describe 'a bar with a bad roster' do
    let(:staleness) { Object.new }
    let(:sut) do
      described_class.new(
        session_data, window: '5h', cache: cache,
        registry: registry, staleness: staleness
      )
    end

    before do
      stub(staleness).stale? { false }
      stub(registry).dude_id { 'robin' }
      stub(registry).roster { raise 'bad roster row' }
    end

    it('has no color') { expect(sut.call).to be_nil }
  end

  describe 'a bar that makes its registry' do
    let(:staleness) { Object.new }
    let(:sut) do
      described_class.new(
        session_data, window: '5h', cache: cache, staleness: staleness
      )
    end

    before do
      stub(staleness).stale? { false }
      stub(cache).session_ids { [] }
      stub(registry).dude_id { nil }
      mock(Dude::Transcript::DudeRegistry).new { registry }
      mock(registry).load
    end

    it('loads the roster it makes') { expect(sut.call).to be_nil }
  end
end
