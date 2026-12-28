require_relative '../../spec_helper'
require_relative '../../../lib/dude/transcript/tally/cache_store'
require_relative '../../../lib/dude/transcript/tally/cache'

describe Dude::Transcript::Tally::CacheStore do
  include RR::DSL

  let(:path) { '/home/user/.claude/dude/usage_cache.json' }
  let(:home_file) { "#{Spec::Home.dir}/.claude/dude/usage_cache.json" }
  let(:fresh) { { version: 2, files: {}, windows: {} } }
  let(:files) { Object.new }
  let(:price_table) { Object.new }
  let(:sut) { described_class.new(path, files:) }

  describe '#load' do
    let(:loaded) { sut.load(price_table).to_h }

    context 'when the file is read' do
      let(:cache) { Object.new }

      before do
        stub(Dude::Transcript::Tally::Cache).new(price_table) { cache }
        mock(files).read(path, encoding: Encoding::UTF_8) { '{"files":{}}' }
        mock(cache).from_h({ 'files' => {} })
      end

      it('fills the cache') { expect(sut.load(price_table)).to be cache }
    end

    context 'when the file is missing' do
      before do
        mock(files).read(path, encoding: Encoding::UTF_8) do
          raise Errno::ENOENT
        end
      end

      it('missing file gives a fresh cache') { expect(loaded).to eq fresh }
    end

    context 'when the JSON is invalid' do
      before { mock(files).read(path, encoding: Encoding::UTF_8) { '{ nope' } }

      it('bad JSON gives a fresh cache') { expect(loaded).to eq fresh }
    end

    context 'when the read raises' do
      before do
        mock(files).read(path, encoding: Encoding::UTF_8) { raise IOError }
      end

      it('raises the unknown read error') do
        expect { loaded }.to raise_error(IOError)
      end
    end

    context 'with the default files' do
      let(:sut) { described_class.new }
      let(:cache) { Object.new }

      before do
        stub(Dude::Transcript::Tally::Cache).new(price_table) { cache }
        mock(Dude::Files).read(home_file, encoding: Encoding::UTF_8) do
          '{"files":{}}'
        end
        mock(cache).from_h({ 'files' => {} })
      end

      it('reads the default path') { expect(sut.load(price_table)).to be cache }
    end
  end

  describe 'the real load' do
    let(:saved_json) do
      '{"version":2,"files":{"/path/to/file":[1.5,5000]},"windows":{}}'
    end
    let(:loaded_cache) { sut.load(price_table) }
    let(:saved_state) { loaded_cache.file_state('/path/to/file') }

    before { stub(files).read(path, encoding: Encoding::UTF_8) { saved_json } }

    it('finds the Float mtime') { expect(saved_state).to eq [1.5, 5000] }

    context 'without the version mark' do
      let(:saved_json) { '{"files":{"/path/to/file":[1.5,5000]},"windows":{}}' }

      it('gives no file state') { expect(saved_state).to be_nil }
    end
  end

  describe '#save' do
    let(:cache) { Object.new }
    let(:data) { { files: {}, windows: {} } }

    before do
      stub(cache).to_h { data }
      mock(files).save(path, data)
    end

    it('saves the cache data to the path') { sut.save(cache) }
  end

  describe 'path' do
    let(:cache) { Object.new }
    let(:data) { { files: {}, windows: {} } }

    before { stub(cache).to_h { data } }

    context 'with an explicit relative path' do
      let(:cache_file) { 'cache/usage_cache.json' }
      let(:store) { described_class.new(cache_file, files:) }

      before { mock(files).save(cache_file, data) }

      it('keeps the relative path') { store.save(cache) }
    end

    context 'with the default path' do
      let(:store) { described_class.new(files:) }

      before { mock(files).save(home_file, data) }

      it('saves to the made-up file') { store.save(cache) }
    end
  end
end
