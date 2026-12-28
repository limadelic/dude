require_relative '../spec_helper'
require_relative '../../lib/dude/transcript/cache_staleness_checker'
require_relative '../../lib/dude/transcript/tally/cache'

describe Dude::Transcript::CacheStalenessChecker do
  include RR::DSL
  let(:sut) { described_class.new(cache_path, files: file_system) }

  let(:cache_path) { '/home/user/.claude/dude/usage_cache.json' }
  let(:file_path) { '/path/to/file.jsonl' }
  let(:file_system) { Object.new }
  let(:stat) { Object.new }
  let(:tracked) { {} }
  let(:cache_text) { JSON.generate(files: tracked, windows: {}) }

  before do
    stub(file_system).read(cache_path, encoding: Encoding::UTF_8) { cache_text }
  end

  describe '#stale?' do
    context 'with a missing cache file' do
      let(:cache_text) { raise Errno::ENOENT }

      it('is stale when the cache file is missing') { expect(sut).to be_stale }
    end

    context 'with a corrupt cache file' do
      let(:cache_text) { 'bad json' }

      it('is stale when the cache JSON is corrupt') { expect(sut).to be_stale }
    end

    context 'with no files tracked' do
      it('is fresh when no files are tracked') { expect(sut).not_to be_stale }
    end

    context 'with a tracked file whose mtime changed' do
      let(:tracked) { { file_path => [1000, 5000] } }

      before do
        stub(file_system).stat(file_path) { stat }
        stub(stat).mtime { Time.at(2000) }
        stub(stat).size { 5000 }
      end

      it('is stale when a file has a new mtime') { expect(sut).to be_stale }
    end

    context 'with a tracked file that grew past its offset' do
      let(:tracked) { { file_path => [1000, 5000] } }

      before do
        stub(file_system).stat(file_path) { stat }
        stub(stat).mtime { Time.at(1000) }
        stub(stat).size { 6000 }
      end

      it('is stale when a file has grown') { expect(sut).to be_stale }
    end

    context 'with tracked files unchanged' do
      let(:tracked) { { file_path => [1000, 5000] } }

      before do
        stub(file_system).stat(file_path) { stat }
        stub(stat).mtime { Time.at(1000) }
        stub(stat).size { 5000 }
      end

      it('is fresh when files are unchanged') { expect(sut).not_to be_stale }
    end

    context 'with a whole-second mtime and its float in the cache' do
      let(:tracked) { { file_path => [100.0, 5000] } }

      before do
        stub(file_system).stat(file_path) { stat }
        stub(stat).mtime { Time.at(100) }
        stub(stat).size { 5000 }
      end

      it('is fresh for a float of that second') { expect(sut).not_to be_stale }
    end

    context 'with a tracked file that is gone' do
      let(:tracked) { { file_path => [1000, 5000] } }

      before do
        stub(file_system).stat(file_path) { raise Errno::ENOENT }
      end

      it('is fresh when a tracked file is gone') { expect(sut).not_to be_stale }
    end

    context 'with a tracked file that cannot be read' do
      let(:tracked) { { file_path => [1000, 5000] } }

      before do
        stub(file_system).stat(file_path) { raise Errno::EACCES }
      end

      it('is stale when a file cannot be read') { expect(sut).to be_stale }
    end
  end

  describe 'the default files' do
    let(:sut) { described_class.new(cache_path) }

    before do
      mock(Dude::Files).read(cache_path, encoding: Encoding::UTF_8) do
        cache_text
      end
    end

    it('reads the cache from File by default') { expect(sut).not_to be_stale }
  end
end
