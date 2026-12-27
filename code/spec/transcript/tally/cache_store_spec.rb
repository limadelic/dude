require_relative '../../spec_helper'
require_relative '../../../lib/dude/transcript/tally/cache_store'
require_relative '../../../lib/dude/transcript/tally/cache'

describe Dude::Transcript::Tally::CacheStore do
  include RR::DSL

  let(:path) { '/home/user/.claude/dude/usage_cache.json' }
  let(:temp_path) { "#{path}.tmp.#{$$}" }
  let(:files) { Object.new }
  let(:tools) { Object.new }
  let(:price_table) { Object.new }
  let(:sut) { described_class.new(path, files:, tools:) }

  describe '#load' do
    let(:cache) { Object.new }

    before { stub(Dude::Transcript::Tally::Cache).new(price_table) { cache } }

    context 'when the file exists' do
      before do
        stub(files).exist?(path) { true }
        stub(files).read(path, encoding: Encoding::UTF_8) { '{"files":{}}' }
        mock(cache).from_h({ 'files' => {} })
      end

      it('returns the cache') { expect(sut.load(price_table)).to be cache }
    end

    context 'when the file does not exist' do
      before do
        stub(files).exist?(path) { false }
        dont_allow(cache).from_h
      end

      it('returns the cache') { expect(sut.load(price_table)).to be cache }
    end

    context 'when the JSON is invalid' do
      before do
        stub(files).exist?(path) { true }
        stub(files).read(path, encoding: Encoding::UTF_8) { '{ nope' }
        dont_allow(cache).from_h
      end

      it('returns the cache') { expect(sut.load(price_table)).to be cache }
    end

    context 'when the read raises' do
      before do
        stub(files).exist?(path) { true }
        stub(files).read(path, encoding: Encoding::UTF_8) { raise IOError }
        dont_allow(cache).from_h
      end

      it('returns the cache') { expect(sut.load(price_table)).to be cache }
    end
  end

  describe 'the real load' do
    let(:text) do
      '{"files":{"/path/to/transcript.jsonl":[1.5,5000]},"windows":{}}'
    end
    let(:loaded) { described_class.new(path, files:, tools:).load(price_table) }
    let(:state) { loaded.file_state('/path/to/transcript.jsonl') }

    before do
      stub(files).exist?(path) { true }
      stub(files).read(path, encoding: Encoding::UTF_8) { text }
    end

    it('finds the Float mtime') { expect(state).to eq [1.5, 5000] }
  end

  describe '#save' do
    let(:cache) { Object.new }

    before do
      stub(cache).to_h { { files: {}, windows: {} } }
      stub(files).rename { :renamed }
    end

    context 'when the folder is made' do
      before do
        mock(tools).mkdir_p('/home/user/.claude/dude')
        stub(files).write
      end

      it('renames the temp file') { expect(sut.save(cache)).to eq :renamed }
    end

    context 'when the cache is written' do
      before do
        stub(tools).mkdir_p
        mock(files).write(temp_path, '{"files":{},"windows":{}}')
      end

      it('renames the temp file') { expect(sut.save(cache)).to eq :renamed }
    end

    context 'when the temp file is renamed' do
      before do
        stub(tools).mkdir_p
        stub(files).write
        mock(files).rename(temp_path, path) { :renamed }
      end

      it('renames the temp file') { expect(sut.save(cache)).to eq :renamed }
    end
  end

  describe 'path' do
    let(:cache) { Object.new }

    before do
      stub(cache).to_h { { files: {}, windows: {} } }
      stub(tools).mkdir_p
      stub(files).write
    end

    context 'with an explicit relative path' do
      let(:cache_file) { 'cache/usage_cache.json' }
      let(:relative) { described_class.new(cache_file, files:, tools:) }

      before { mock(files).rename(is_a(String), cache_file) }

      it('keeps the relative path') { relative.save(cache) }
    end

    context 'with the default path' do
      let(:default_sut) { described_class.new(nil, files:, tools:) }
      let(:default_path) { File.expand_path(described_class::DEFAULT_PATH) }

      before { mock(files).rename(is_a(String), default_path) }

      it('expands the default path') { default_sut.save(cache) }
    end
  end
end
