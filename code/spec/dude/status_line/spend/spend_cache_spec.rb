require_relative '../../../spec_helper'
require 'dude/status_line/spend/spend_cache'
require 'tmpdir'

describe Dude::StatusLine::Spend::SpendCache do
  include RR::DSL
  let(:cache_path) { File.expand_path('~/.claude/.spend-cache.json') }
  let(:sut) { described_class.new(cache_path) }

  describe '#fetch' do
    it 'returns cached value when cache is fresh (< 5 min)' do
      cached = {
        'updated_at' => (Time.now - 60).iso8601,
        'spend' => 25.50,
        'limit' => 250.0
      }
      stub(File).exist?(cache_path) { true }
      stub(File).read(cache_path) { JSON.generate(cached) }

      usage = sut.fetch { fail 'should not call block' }

      expect(usage).to eq(spend: 25.50, limit: 250.0)
    end

    it 'reads an old cache with no limit' do
      cached = {
        'updated_at' => (Time.now - 60).iso8601,
        'spend' => 25.50
      }
      stub(File).exist?(cache_path) { true }
      stub(File).read(cache_path) { JSON.generate(cached) }

      usage = sut.fetch { fail 'should not call block' }

      expect(usage).to eq(spend: 25.50, limit: nil)
    end

    it 'calls block and updates cache when cache is stale (> 5 min)' do
      cached = {
        'updated_at' => (Time.now - 400).iso8601,
        'spend' => 20.00
      }
      stub(File).exist?(cache_path) { true }
      stub(File).read(cache_path) { JSON.generate(cached) }
      stub(File).write(cache_path, anything) { nil }

      usage = sut.fetch { { spend: 35.75, limit: 250.0 } }

      expect(usage).to eq(spend: 35.75, limit: 250.0)
    end

    it 'calls block when cache missing' do
      stub(File).exist?(cache_path) { false }
      stub(File).write(cache_path, anything) { nil }

      usage = sut.fetch { { spend: 42.00, limit: nil } }

      expect(usage).to eq(spend: 42.00, limit: nil)
    end

    it 'writes cache in JSON format with the limit' do
      stub(File).exist?(cache_path) { false }
      written_data = nil
      stub(File).write(cache_path, is_a(String)) { |path, data|
        written_data = JSON.parse(data)
      }

      sut.fetch { { spend: 15.5, limit: 250.0 } }

      expect(written_data['spend']).to eq(15.5)
      expect(written_data['limit']).to eq(250.0)
      expect(written_data['updated_at']).to match(/^\d{4}-\d{2}-\d{2}T/)
    end

    it 'returns block value when cache JSON parse fails' do
      stub(File).exist?(cache_path) { true }
      stub(File).read(cache_path) { 'invalid json' }
      stub(File).write(cache_path, anything) { nil }

      usage = sut.fetch { { spend: 50.0, limit: nil } }

      expect(usage).to eq(spend: 50.0, limit: nil)
    end

    it 'keeps the last good value when the call fails' do
      cached = {
        'updated_at' => (Time.now - 400).iso8601,
        'spend' => 20.0, 'limit' => 250.0
      }
      stub(File).exist?(cache_path) { true }
      stub(File).read(cache_path) { JSON.generate(cached) }
      written = nil
      stub(File).write(cache_path, is_a(String)) do |_, data|
        written = JSON.parse(data)
      end

      usage = sut.fetch { nil }

      expect(usage).to eq(spend: 20.0, limit: 250.0)
      expect(written['spend']).to eq(20.0)
      expect(written['limit']).to eq(250.0)
      expect(Time.now - Time.iso8601(written['updated_at'])).to be < 5
    end

    it 'has no value when the call fails and there is no cache' do
      stub(File).exist?(cache_path) { false }
      stub(File).read(cache_path) { raise Errno::ENOENT }
      stub(File).write(cache_path, anything) { nil }

      expect(sut.fetch { nil }[:spend]).to be_nil
    end

    it 'makes no second call after a failed one with no cache' do
      Dir.mktmpdir do |dir|
        cache = described_class.new(File.join(dir, 'cache.json'))
        calls = 0
        2.times { cache.fetch { (calls += 1) && nil } }

        expect(calls).to eq(1)
      end
    end
  end
end
