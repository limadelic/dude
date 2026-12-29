require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/transcript_command'
require_relative '../../../lib/dude/transcript/tally/cache_store'
require_relative '../../../lib/dude/transcript/tally/scanner'
require_relative '../../../lib/dude/status_line/price_table'

module Dude
  module Helpers
    describe TranscriptCommand do
      let(:price) { Object.new }
      let(:cache) { Object.new }
      let(:store) { Object.new }
      let(:scanner) { Object.new }
      let(:held) { false }
      let(:lock) { '/fixture/.claude/dude/usage_cache.json.lock' }
      let(:jsonl) { '/fixture/.claude/projects/**/*.jsonl' }
      let(:paths) { ['/fixture/a.jsonl'] }
      let(:windows) { ['5h', '7d'] }
      let(:sut) { described_class.new(scanner: -> { scanner }) }
      let(:done) { 'scan complete' }
      let(:failed) { 'scan error: Permission denied' }
      let(:name_error) { "transcript takes no name\n" }
      let(:desc) { /^Scan transcripts and update usage cache$/ }
      let(:dew) { described_class.start(%w[dew]) }

      def scan
        sut.scan
      end

      def scan_help = described_class.start(%w[help scan])

      def stub_store
        stub(StatusLine::PriceTable).new.with_no_args { price }
        stub(Transcript::Tally::CacheStore).new.with_no_args { store }
        stub(store).load(price) { cache }
        stub(store).save(cache)
      end

      def stub_scanner = stub(scanner).scan(cache, paths, windows)

      let(:config) { { class_options: { 'quiet' => true } } }
      let(:made) { described_class.new([], {}, config) }

      it('aborts when a name follows') { expect_abort(name_error) { dew } }

      it('keeps the class options') do
        expect(made.options['quiet']).to be(true)
      end

      it('names the usage cache') do
        expect { scan_help }.to output(desc).to_stdout
      end

      context 'when scanning' do
        before do
          stub(StatusLine::PriceTable).new.with_no_args { price }
          stub(Transcript::Tally::CacheStore).new.with_no_args { store }
          mock(store).load(price) { cache }
          stub(Env).home { '/fixture' }
          mock(Files).glob(jsonl) { paths }
          mock(Files).exist?(lock) { held }
        end

        context 'when the scan finishes' do
          before do
            stub(scanner).scan(cache, paths, windows)
            stub(store).save(cache)
            mock(Terminal).puts(done)
          end

          it('prints scan complete') { scan }

          context 'with a lock held' do
            let(:held) { true }

            before { mock(Files).delete(lock) }

            it('drops the lock') { scan }
          end

          context 'with no lock held' do
            before { dont_allow(Files).delete(lock) }

            it('deletes nothing') { scan }
          end
        end

        context 'when the scan is saved' do
          before do
            mock(scanner).scan(cache, paths, windows)
            mock(store).save(cache)
            mock(Terminal).puts(done)
          end

          it('saves the cache that was scanned') { scan }

          it('scans the paths in the 5h and 7d windows') { scan }
        end

        context 'when the scan fails on a file' do
          before do
            mock(scanner).scan(cache, paths, windows) { raise Files::Refused }
            dont_allow(store).save(cache)
            mock(Terminal).puts(failed)
          end

          it('prints the error') { scan }
        end

        context 'when the scan is interrupted' do
          let(:held) { true }

          before do
            mock(scanner).scan(cache, paths, windows) { raise Interrupt }
            dont_allow(store).save(cache)
            mock(Files).delete(lock)
          end

          it('drops the lock') { expect { scan }.to raise_error(Interrupt) }
        end
      end

      context 'with the default files' do
        let(:sut) { described_class.new(scanner: -> { scanner }) }

        before do
          stub_store
          stub_scanner
          stub(Env).home { '/fixture' }
          mock(Files).glob(jsonl) { paths }
          mock(Files).exist?(lock) { false }
          mock(Terminal).puts(done)
        end

        it('checks the lock with File') { scan }

        it('globs the transcripts with Dir') { scan }
      end

      context 'with the default scanner' do
        let(:sut) { described_class.new }

        before do
          stub_store
          stub_scanner
          stub(Env).home { '/fixture' }
          stub(Files).exist?(lock) { false }
          stub(Files).glob(jsonl) { paths }
          mock(Transcript::Tally::Scanner).new { scanner }
          mock(Terminal).puts(done)
        end

        it('scans with a Scanner') { scan }
      end
    end
  end
end
