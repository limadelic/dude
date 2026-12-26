require 'tmpdir'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/bands/week_band'
require_relative '../../examples/fresh_usage_cache'
require_relative '../../../lib/dude/transcript/tally/cache_store'
require_relative '../../../lib/dude/transcript/tally/cache'
require_relative '../../../lib/dude/transcript/dude_registry'

describe Dude::StatusLine::Bands::WeekBand do
  include_context 'band spec setup'

  context 'with yellow band in 7d window' do
    let(:session_data) { { 'session_name' => 'test_dude' } }

    it 'returns :yellow' do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

        cache_data = {
          files: {},
          windows: {
            '7d' => {
              start: 0,
              costs: {
                'dude-1' => 30,
                'dude-2' => 10,
                'dude-3' => 5
              },
              seen_ids: []
            }
          }
        }
        json_str = JSON.generate(cache_data)
        File.write(cache_path, json_str)

        dudes_data = {
          'silos' => {
            'test_dude' => { 'id' => 'dude-1' },
            'other_dude' => { 'id' => 'dude-2' },
            'third_dude' => { 'id' => 'dude-3' }
          }
        }
        File.write(dudes_path, JSON.generate(dudes_data))

        cache_store = Dude::Transcript::Tally::CacheStore.new(cache_path)
        registry = Dude::Transcript::DudeRegistry.new(dudes_path)
        registry.load

        parsed_cache_data = JSON.parse(json_str, symbolize_names: true)
        cache = Dude::Transcript::Tally::Cache.new(SimplePriceTable.new)
        cache.from_h(parsed_cache_data)

        sut = described_class.new(
          session_data, cache: cache,
          registry: registry, cache_path: cache_path
        )
        expect(sut.call).to eq(:yellow)
      end
    end
  end

  context 'with red band in 7d window' do
    let(:session_data) { { 'session_name' => 'test_dude' } }

    it 'returns :red' do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

        cache_data = {
          files: {},
          windows: {
            '7d' => {
              start: 0,
              costs: {
                'dude-1' => 90,
                'dude-2' => 10,
                'dude-3' => 10,
                'dude-4' => 10
              },
              seen_ids: []
            }
          }
        }
        json_str = JSON.generate(cache_data)
        File.write(cache_path, json_str)

        dudes_data = {
          'silos' => {
            'test_dude' => { 'id' => 'dude-1' },
            'other_dude' => { 'id' => 'dude-2' },
            'third_dude' => { 'id' => 'dude-3' },
            'fourth_dude' => { 'id' => 'dude-4' }
          }
        }
        File.write(dudes_path, JSON.generate(dudes_data))

        cache_store = Dude::Transcript::Tally::CacheStore.new(cache_path)
        registry = Dude::Transcript::DudeRegistry.new(dudes_path)
        registry.load

        parsed_cache_data = JSON.parse(json_str, symbolize_names: true)
        cache = Dude::Transcript::Tally::Cache.new(SimplePriceTable.new)
        cache.from_h(parsed_cache_data)

        sut = described_class.new(
          session_data, cache: cache,
          registry: registry, cache_path: cache_path
        )
        expect(sut.call).to eq(:red)
      end
    end
  end

  context 'when only 1 active dude in 7d' do
    include_context 'fresh usage cache'
    let(:session_data) { { 'session_name' => 'test_dude' } }
    let(:sut) do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

        cache_data = {
          files: {},
          windows: {
            '7d' => {
              start: 0,
              costs: { 'dude-1' => 10 },
              seen_ids: []
            }
          }
        }
        File.write(cache_path, JSON.generate(cache_data))

        dudes_data = {
          'silos' => {
            'test_dude' => { 'id' => 'dude-1' }
          }
        }
        File.write(dudes_path, JSON.generate(dudes_data))

        cache_store = Dude::Transcript::Tally::CacheStore.new(cache_path)
        registry = Dude::Transcript::DudeRegistry.new(dudes_path)
        registry.load
        cache = cache_store.load(SimplePriceTable.new)

        described_class.new(session_data, cache: cache, registry: registry)
      end
    end

    it 'returns nil' do
      expect(sut.call).to be_nil
    end
  end
end
