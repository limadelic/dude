require_relative '../../../spec_helper'
require 'dude/status_line/spend/spend_cache'

describe Dude::StatusLine::Spend::SpendCache do
  include RR::DSL

  let(:path) { '/h/.claude/.spend-cache.json' }
  let(:files) { Object.new }
  let(:clock) { Object.new }
  let(:now) { Time.parse('2026-12-26T10:00:00Z') }
  let(:sut) { described_class.new(path, files:, clock:) }
  let(:age) { 60 }
  let(:cached) do
    { 'updated_at' => (now - age).iso8601, 'spend' => 25.5, 'limit' => 250.0 }
  end
  let(:text) { JSON.generate(cached) }
  let(:cache_value) { { spend: 25.5, limit: 250.0 } }
  let(:live) { { spend: 35.75, limit: 250.0 } }
  let(:old_value) { { spend: 20.0, limit: 250.0 } }
  let(:empty) { { spend: nil, limit: nil } }
  let(:saved) { [] }
  let(:wrote) { saved.last }
  let(:stamp) { now.iso8601 }
  let(:write_fails) { false }
  let(:usage) { sut.fetch { live } }

  before do
    stub(clock).now { now }
    stub(files).read(path) { text }
    stub(files).write(path, anything) do |_, data|
      saved << JSON.parse(data)
      raise Errno::EACCES if write_fails
    end
  end

  describe '#fetch' do
    context 'with a fresh cache' do
      let(:usage) { sut.fetch { raise 'asked' } }

      it('returns the cached value') { expect(usage).to eq cache_value }
    end

    context 'with an old cache that has no limit' do
      let(:usage) { sut.fetch { raise 'asked' } }
      let(:cached) { { 'updated_at' => (now - 60).iso8601, 'spend' => 25.5 } }
      let(:no_limit) { { spend: 25.5, limit: nil } }

      it('reads the missing limit as nil') { expect(usage).to eq no_limit }
    end

    context 'with a cache exactly 300 seconds old' do
      let(:age) { 300 }

      it('a cache 300 seconds old is stale') { expect(usage).to eq live }
    end

    context 'with a stale cache' do
      let(:age) { 400 }

      before { usage }

      it('a stale cache gives the live value') { expect(usage).to eq live }
      it('stale: saves spend') { expect(wrote).to include('spend' => 35.75) }
      it('saves the live limit') { expect(wrote).to include('limit' => 250.0) }
      it('stamps the save') { expect(wrote['updated_at']).to eq stamp }
    end

    context 'with a stale cache and a failed call' do
      let(:age) { 400 }
      let(:cached) do
        { 'updated_at' => (now - age).iso8601, 'spend' => 20.0, 'limit' => 250 }
      end
      let(:usage) { sut.fetch { nil } }

      before { usage }

      it('keeps the last good value') { expect(usage).to eq old_value }
      it('saves the old spend') { expect(wrote).to include('spend' => 20.0) }
    end

    context 'with no cache file' do
      let(:text) { raise Errno::ENOENT }

      before { usage }

      it('no cache file reads live') { expect(usage).to eq live }
      it('no cache: saves') { expect(wrote).to include('spend' => 35.75) }
    end

    context 'with no cache and a failed call' do
      let(:text) { raise Errno::ENOENT }
      let(:usage) { sut.fetch { nil } }

      before { usage }

      it('has no value') { expect(usage).to eq empty }
      it('saves an empty spend') { expect(wrote).to include('spend' => nil) }
    end

    context 'with a cache that is not JSON' do
      let(:text) { 'invalid json' }

      it('a cache that is not JSON') { expect(usage).to eq live }
    end

    context 'when the disk write fails' do
      let(:age) { 400 }
      let(:write_fails) { true }

      it('failed disk write reads live') { expect(usage).to eq live }
    end

    context 'with no path given' do
      let(:path) { File.expand_path('~/.claude/.spend-cache.json') }
      let(:sut) { described_class.new(nil, files:, clock:) }
      let(:age) { 400 }

      before { usage }

      it('saves once to the home folder') { expect(saved.size).to eq 1 }
    end

    context 'with the default path' do
      let(:sut) { described_class.new(files:, clock:) }
      let(:age) { 400 }
      let(:home) { File.expand_path('~/.claude/.spend-cache.json') }

      before { mock(files).write(home, anything) }

      it('writes to the home folder') { expect(usage).to eq live }
    end

    context 'with the real clock' do
      let(:sut) { described_class.new(path, files:) }
      let(:age) { 400 }
      let(:real) { Time.parse(wrote['updated_at']) }

      before { usage }

      it('stamps the time') { expect(real).to be_within(5).of(Time.now) }
    end

    context 'with the real files' do
      let(:sut) { described_class.new(path, clock:) }

      before do
        mock(File).read(path) { raise Errno::ENOENT }
        mock(File).write(path, anything)
      end

      it('asks the real files') { expect(sut.fetch { live }).to eq live }
    end
  end

  describe '#saved' do
    it('returns the cache') { expect(sut.saved).to eq cache_value }

    context 'with a cache 3 days old' do
      let(:age) { 3 * 24 * 3600 }

      it('returns a 3 day cache') { expect(sut.saved).to eq cache_value }
    end

    context 'with no cache file' do
      let(:text) { raise Errno::ENOENT }

      it('has nothing') { expect(sut.saved).to be_nil }
    end
  end
end
