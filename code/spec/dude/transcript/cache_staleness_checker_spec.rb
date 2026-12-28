require_relative '../../spec_helper'
require_relative '../../../lib/dude/transcript/cache_staleness_checker'
require_relative '../../../lib/dude/transcript/tally/cache'

module Dude
  module Transcript
    describe CacheStalenessChecker do
      let(:sut) { described_class.new(cache_path) }

      let(:cache_path) { '/home/user/.claude/dude/usage_cache.json' }
      let(:file_path) { '/path/to/file.jsonl' }
      let(:stat) { Object.new }
      let(:tracked) { {} }
      let(:cache_text) { JSON.generate(files: tracked, windows: {}) }

      before do
        stub(Files).read(cache_path, encoding: 'UTF-8') { cache_text }
      end

      describe '#stale?' do
        context 'with a missing cache file' do
          let(:cache_text) { raise Files::Gone }

          it('is stale when the cache file is missing') do
            expect(sut).to be_stale
          end
        end

        context 'with a corrupt cache file' do
          let(:cache_text) { 'bad json' }

          it('is stale when the cache JSON is corrupt') do
            expect(sut).to be_stale
          end
        end

        context 'with no files tracked' do
          it('is fresh when no files are tracked') do
            expect(sut).not_to be_stale
          end
        end

        context 'with a tracked file whose mtime changed' do
          let(:tracked) { { file_path => [1000, 5000] } }

          before do
            stub(Files).stat(file_path) { stat }
            stub(stat).mtime { Time.at(2000) }
            stub(stat).size { 5000 }
          end

          it('is stale when a file has a new mtime') { expect(sut).to be_stale }
        end

        context 'with a tracked file that grew past its offset' do
          let(:tracked) { { file_path => [1000, 5000] } }

          before do
            stub(Files).stat(file_path) { stat }
            stub(stat).mtime { Time.at(1000) }
            stub(stat).size { 6000 }
          end

          it('is stale when a file has grown') { expect(sut).to be_stale }
        end

        context 'with tracked files unchanged' do
          let(:tracked) { { file_path => [1000, 5000] } }

          before do
            stub(Files).stat(file_path) { stat }
            stub(stat).mtime { Time.at(1000) }
            stub(stat).size { 5000 }
          end

          it('is fresh when files are unchanged') do
            expect(sut).not_to be_stale
          end
        end

        context 'with a whole-second mtime and its float in the cache' do
          let(:tracked) { { file_path => [100.0, 5000] } }

          before do
            stub(Files).stat(file_path) { stat }
            stub(stat).mtime { Time.at(100) }
            stub(stat).size { 5000 }
          end

          it('is fresh for a float of that second') do
            expect(sut).not_to be_stale
          end
        end

        context 'with a tracked file that is gone' do
          let(:tracked) { { file_path => [1000, 5000] } }

          before do
            stub(Files).seen(file_path) { nil }
          end

          it('is fresh when a tracked file is gone') do
            expect(sut).not_to be_stale
          end
        end

        context 'with a tracked file that cannot be read' do
          let(:tracked) { { file_path => [1000, 5000] } }

          before do
            stub(Files).stat(file_path) { raise Files::Refused }
          end

          it('is stale when a file cannot be read') { expect(sut).to be_stale }
        end
      end

      describe 'the default files' do
        let(:sut) { described_class.new(cache_path) }

        before do
          mock(Files).read(cache_path, encoding: 'UTF-8') do
            cache_text
          end
        end

        it('reads the cache from File by default') do
          expect(sut).not_to be_stale
        end
      end
    end
  end
end
