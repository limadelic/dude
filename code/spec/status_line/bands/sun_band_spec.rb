require 'tmpdir'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/bands/sun_band'
require_relative '../../examples/fresh_usage_cache'
require_relative '../../../lib/dude/transcript/tally/cache_store'
require_relative '../../../lib/dude/transcript/tally/cache'
require_relative '../../../lib/dude/transcript/dude_registry'

describe Dude::StatusLine::Bands::SunBand do
  include_context 'band spec setup'

  context 'when no session_name, customTitle, or agentName' do
    include_context 'fresh usage cache'
    let(:session_data) { {} }
    let(:sut) do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

        cache_data = {
          files: {},
          windows: {}
        }
        File.write(cache_path, JSON.generate(cache_data))

        dudes_data = {
          'silos' => {}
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

  context 'with yellow band (ratio 2.0-2.9)' do
    include_context 'fresh usage cache'
    let(:session_data) { { 'session_name' => 'test_dude' } }

    it 'returns :yellow' do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

        cache_data = {
          files: {},
          windows: {
            '5h' => {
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

  context 'with red band (ratio >= 3.0)' do
    include_context 'fresh usage cache'
    let(:session_data) { { 'session_name' => 'test_dude' } }

    it 'returns :red' do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

        cache_data = {
          files: {},
          windows: {
            '5h' => {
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

  context 'when only 1 active dude' do
    include_context 'fresh usage cache'
    let(:session_data) { { 'session_name' => 'test_dude' } }
    let(:sut) do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

        cache_data = {
          files: {},
          windows: {
            '5h' => {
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

  context 'when 0 active dudes' do
    include_context 'fresh usage cache'
    let(:session_data) { { 'session_name' => 'test_dude' } }
    let(:sut) do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

        cache_data = {
          files: {},
          windows: {
            '5h' => {
              start: 0,
              costs: {},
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

  context 'when cache file is missing' do
    include_context 'fresh usage cache'
    let(:session_data) { { 'session_name' => 'test_dude' } }
    let(:sut) do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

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

    it 'returns nil and does not raise' do
      expect(sut.call).to be_nil
    end
  end

  context 'when cache file is corrupt' do
    include_context 'fresh usage cache'
    let(:session_data) { { 'session_name' => 'test_dude' } }
    let(:sut) do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

        File.write(cache_path, 'invalid json {')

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

    it 'returns nil and does not raise' do
      expect(sut.call).to be_nil
    end
  end

  context 'when the roster is missing' do
    include_context 'fresh usage cache'
    let(:session_data) { { 'session_name' => 'test_dude' } }
    let(:sut) do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

        cache_data = {
          files: {},
          windows: {}
        }
        File.write(cache_path, JSON.generate(cache_data))

        cache_store = Dude::Transcript::Tally::CacheStore.new(cache_path)
        registry = Dude::Transcript::DudeRegistry.new(dudes_path)
        registry.load
        cache = cache_store.load(SimplePriceTable.new)

        described_class.new(session_data, cache: cache, registry: registry)
      end
    end

    it 'returns nil and does not raise' do
      expect(sut.call).to be_nil
    end
  end

  context 'when the roster is corrupt' do
    include_context 'fresh usage cache'
    let(:session_data) { { 'session_name' => 'test_dude' } }
    let(:sut) do
      Dir.mktmpdir do |tmpdir|
        cache_path = File.join(tmpdir, 'cache.json')
        dudes_path = File.join(tmpdir, 'silos.json')

        cache_data = {
          files: {},
          windows: {}
        }
        File.write(cache_path, JSON.generate(cache_data))

        File.write(dudes_path, 'invalid json {')

        cache_store = Dude::Transcript::Tally::CacheStore.new(cache_path)
        registry = Dude::Transcript::DudeRegistry.new(dudes_path)
        registry.load
        cache = cache_store.load(SimplePriceTable.new)

        described_class.new(session_data, cache: cache, registry: registry)
      end
    end

    it 'returns nil and does not raise' do
      expect(sut.call).to be_nil
    end
  end

  context 'when cache is missing' do
    let(:session_data) { { 'session_name' => 'test_dude' } }
    let(:cache_data_content) { { files: {}, windows: {} } }
    let(:transcript_mtime_delta) { nil }
    let(:dudes_config) { { 'test_dude' => { 'id' => 'dude-1' } } }
    let(:cache_path_to_sut) { @cache_path }
    let(:should_write_lock_file) { false }
    let(:use_manual_cache_creation) { false }

    around do |example|
      Dir.mktmpdir do |tmpdir|
        @tmpdir = tmpdir
        @cache_path = File.join(tmpdir, 'cache.json')
        @dudes_path = File.join(tmpdir, 'silos.json')
        example.run
      end
    end

    before do
      dudes_data = { 'silos' => dudes_config }
      File.write(@dudes_path, JSON.generate(dudes_data))

      if transcript_mtime_delta
        transcript_file = File.join(@tmpdir, 'transcript.jsonl')
        File.write(transcript_file, '')
        cached_mtime = Time.at(1000).to_i
        actual_mtime = Time.at(1000 + transcript_mtime_delta).to_i
        File.utime(actual_mtime, actual_mtime, transcript_file)
        cache_data_content[:files] = { transcript_file => [cached_mtime, 0] }
      end

      if cache_data_content.any?
        File.write(@cache_path, JSON.generate(cache_data_content))
      end

      if should_write_lock_file
        File.write("#{@cache_path}.lock", '12345')
      end
    end

    let(:sut) do
      cache_store = Dude::Transcript::Tally::CacheStore.new(@cache_path)
      registry = Dude::Transcript::DudeRegistry.new(@dudes_path)
      registry.load

      if use_manual_cache_creation
        parsed_cache_data = JSON.parse(
          File.read(@cache_path),
          symbolize_names: true
        )
        cache = Dude::Transcript::Tally::Cache.new(SimplePriceTable.new)
        cache.from_h(parsed_cache_data)
      else
        cache = cache_store.load(SimplePriceTable.new)
      end

      sut_opts = { cache: cache, registry: registry }
      sut_opts[:cache_path] = cache_path_to_sut if cache_path_to_sut
      described_class.new(session_data, **sut_opts)
    end

    it 'returns nil (no band until cache is warm)' do
      expect(sut.call).to be_nil
    end
  end

  context 'when cache is stale' do
    let(:session_data) { { 'session_name' => 'test_dude' } }
    let(:cache_data_content) { { files: {}, windows: {} } }
    let(:transcript_mtime_delta) { 1000 }
    let(:dudes_config) { { 'test_dude' => { 'id' => 'dude-1' } } }
    let(:cache_path_to_sut) { @cache_path }
    let(:should_write_lock_file) { false }
    let(:use_manual_cache_creation) { false }

    around do |example|
      Dir.mktmpdir do |tmpdir|
        @tmpdir = tmpdir
        @cache_path = File.join(tmpdir, 'cache.json')
        @dudes_path = File.join(tmpdir, 'silos.json')
        example.run
      end
    end

    before do
      dudes_data = { 'silos' => dudes_config }
      File.write(@dudes_path, JSON.generate(dudes_data))

      if transcript_mtime_delta
        transcript_file = File.join(@tmpdir, 'transcript.jsonl')
        File.write(transcript_file, '')
        cached_mtime = Time.at(1000).to_i
        actual_mtime = Time.at(1000 + transcript_mtime_delta).to_i
        File.utime(actual_mtime, actual_mtime, transcript_file)
        cache_data_content[:files] = { transcript_file => [cached_mtime, 0] }
      end

      if cache_data_content.any?
        File.write(@cache_path, JSON.generate(cache_data_content))
      end

      if should_write_lock_file
        File.write("#{@cache_path}.lock", '12345')
      end
    end

    let(:sut) do
      cache_store = Dude::Transcript::Tally::CacheStore.new(@cache_path)
      registry = Dude::Transcript::DudeRegistry.new(@dudes_path)
      registry.load

      if use_manual_cache_creation
        parsed_cache_data = JSON.parse(
          File.read(@cache_path),
          symbolize_names: true
        )
        cache = Dude::Transcript::Tally::Cache.new(SimplePriceTable.new)
        cache.from_h(parsed_cache_data)
      else
        cache = cache_store.load(SimplePriceTable.new)
      end

      sut_opts = { cache: cache, registry: registry }
      sut_opts[:cache_path] = cache_path_to_sut if cache_path_to_sut
      described_class.new(session_data, **sut_opts)
    end

    it 'returns nil (no band until cache is warm)' do
      expect(sut.call).to be_nil
    end
  end

  context 'when cache is fresh (not stale and lock held)' do
    let(:session_data) { { 'session_name' => 'test_dude' } }
    let(:cache_data_content) do
      {
        files: {},
        windows: {
          '5h' => {
            start: 0,
            costs: { 'dude-1' => 30, 'dude-2' => 10 },
            seen_ids: []
          }
        }
      }
    end
    let(:transcript_mtime_delta) { 0 }
    let(:dudes_config) do
      {
        'test_dude' => { 'id' => 'dude-1' },
        'other_dude' => { 'id' => 'dude-2' }
      }
    end
    let(:cache_path_to_sut) { @cache_path }
    let(:should_write_lock_file) { true }
    let(:use_manual_cache_creation) { true }

    around do |example|
      Dir.mktmpdir do |tmpdir|
        @tmpdir = tmpdir
        @cache_path = File.join(tmpdir, 'cache.json')
        @dudes_path = File.join(tmpdir, 'silos.json')
        example.run
      end
    end

    before do
      dudes_data = { 'silos' => dudes_config }
      File.write(@dudes_path, JSON.generate(dudes_data))

      if transcript_mtime_delta
        transcript_file = File.join(@tmpdir, 'transcript.jsonl')
        File.write(transcript_file, '')
        cached_mtime = Time.at(1000).to_i
        actual_mtime = Time.at(1000 + transcript_mtime_delta).to_i
        File.utime(actual_mtime, actual_mtime, transcript_file)
        cache_data_content[:files] = { transcript_file => [cached_mtime, 0] }
      end

      if cache_data_content.any?
        File.write(@cache_path, JSON.generate(cache_data_content))
      end

      if should_write_lock_file
        File.write("#{@cache_path}.lock", '12345')
      end
    end

    let(:sut) do
      cache_store = Dude::Transcript::Tally::CacheStore.new(@cache_path)
      registry = Dude::Transcript::DudeRegistry.new(@dudes_path)
      registry.load

      if use_manual_cache_creation
        parsed_cache_data = JSON.parse(
          File.read(@cache_path),
          symbolize_names: true
        )
        cache = Dude::Transcript::Tally::Cache.new(SimplePriceTable.new)
        cache.from_h(parsed_cache_data)
      else
        cache = cache_store.load(SimplePriceTable.new)
      end

      sut_opts = { cache: cache, registry: registry }
      sut_opts[:cache_path] = cache_path_to_sut if cache_path_to_sut
      described_class.new(session_data, **sut_opts)
    end

    context 'with yellow band' do
      let(:cache_data_content) do
        {
          files: {},
          windows: {
            '5h' => {
              start: 0,
              costs: { 'dude-1' => 30, 'dude-2' => 10, 'dude-3' => 5 },
              seen_ids: []
            }
          }
        }
      end
      let(:dudes_config) do
        {
          'test_dude' => { 'id' => 'dude-1' },
          'other_dude' => { 'id' => 'dude-2' },
          'third_dude' => { 'id' => 'dude-3' }
        }
      end

      it 'returns yellow band' do
        expect(sut.call).to eq(:yellow)
      end
    end
  end
end
