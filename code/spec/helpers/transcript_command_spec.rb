require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/transcript_command'
require_relative '../../lib/dude/transcript/tally/cache_store'
require_relative '../../lib/dude/transcript/tally/scanner'
require_relative '../../lib/dude/status_line/price_table'

describe Dude::Helpers::TranscriptCommand do
  include RR::DSL

  let(:price) { Object.new }
  let(:cache) { Object.new }
  let(:store) { Object.new }
  let(:scanner) { Object.new }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:held) { false }
  let(:lock) { '/fixture/usage_cache.json.lock' }
  let(:jsonl) { '/fixture/**/*.jsonl' }
  let(:paths) { ['/fixture/a.jsonl'] }
  let(:windows) { ['5h', '7d'] }
  let(:sut) { described_class.new(files:, dirs:, scanner: -> { scanner }) }
  let(:done) { "scan complete\n" }
  let(:failed) { "scan error: Permission denied\n" }
  let(:name_error) { "failed: transcript takes no name\n" }
  let(:desc) { /^Scan transcripts and update usage cache$/ }
  let(:dew) { described_class.start(%w[dew]) }

  def scan
    sut.scan
  end

  def scan_help = described_class.start(%w[help scan])

  def stub_store
    stub(Dude::StatusLine::PriceTable).new.with_no_args { price }
    stub(Dude::Transcript::Tally::CacheStore).new.with_no_args { store }
    stub(store).load(price) { cache }
    stub(store).save(cache)
  end

  def stub_scanner = stub(scanner).scan(cache, paths, windows)

  let(:config) { { class_options: { 'quiet' => true } } }
  let(:made) { described_class.new([], {}, config) }

  it('aborts when a name follows') { expect_abort(name_error) { dew } }

  it('keeps the class options') { expect(made.options['quiet']).to be(true) }

  it('names the usage cache') { expect { scan_help }.to output(desc).to_stdout }

  context 'when scanning' do
    before do
      stub(Dude::StatusLine::PriceTable).new.with_no_args { price }
      stub(Dude::Transcript::Tally::CacheStore).new.with_no_args { store }
      mock(store).load(price) { cache }
      mock(files).expand_path('~/.claude/projects/**/*.jsonl') { jsonl }
      mock(files).expand_path('~/.claude/dude/usage_cache.json.lock') { lock }
      mock(dirs).glob(jsonl) { paths }
      mock(files).exist?(lock) { held }
    end

    context 'when the scan finishes' do
      before do
        stub(scanner).scan(cache, paths, windows)
        stub(store).save(cache)
      end

      it('prints scan complete') { expect { scan }.to output(done).to_stdout }

      context 'with a lock held' do
        let(:held) { true }

        before { mock(files).delete(lock) }

        it('drops the lock') { scan }
      end

      context 'with no lock held' do
        before { dont_allow(files).delete(lock) }

        it('deletes nothing') { scan }
      end
    end

    context 'when the scan is saved' do
      before do
        mock(scanner).scan(cache, paths, windows)
        mock(store).save(cache)
      end

      it('saves the cache that was scanned') { scan }

      it('scans the paths in the 5h and 7d windows') { scan }
    end

    context 'when the scan fails on a file' do
      before do
        mock(scanner).scan(cache, paths, windows) { raise Errno::EACCES }
        dont_allow(store).save(cache)
      end

      it('prints the error') { expect { scan }.to output(failed).to_stdout }
    end

    context 'when the scan is interrupted' do
      let(:held) { true }

      before do
        mock(scanner).scan(cache, paths, windows) { raise Interrupt }
        dont_allow(store).save(cache)
        mock(files).delete(lock)
      end

      it('drops the lock') { expect { scan }.to raise_error(Interrupt) }
    end
  end

  context 'with the default files' do
    let(:sut) { described_class.new(dirs:, scanner: -> { scanner }) }

    before do
      stub_store
      stub_scanner
      stub(File).expand_path('~/.claude/projects/**/*.jsonl') { jsonl }
      stub(File).expand_path('~/.claude/dude/usage_cache.json.lock') { lock }
      stub(dirs).glob(jsonl) { paths }
      mock(File).exist?(lock) { false }
    end

    it('checks the lock with File') { scan }
  end

  context 'with the default dirs' do
    let(:sut) { described_class.new(files:, scanner: -> { scanner }) }

    before do
      stub_store
      stub_scanner
      stub(files).expand_path('~/.claude/projects/**/*.jsonl') { jsonl }
      stub(files).expand_path('~/.claude/dude/usage_cache.json.lock') { lock }
      stub(files).exist?(lock) { false }
      mock(Dir).glob(jsonl) { paths }
    end

    it('globs the transcripts with Dir') { scan }
  end

  context 'with the default scanner' do
    let(:sut) { described_class.new(files:, dirs:) }

    before do
      stub_store
      stub_scanner
      stub(files).expand_path('~/.claude/projects/**/*.jsonl') { jsonl }
      stub(files).expand_path('~/.claude/dude/usage_cache.json.lock') { lock }
      stub(files).exist?(lock) { false }
      stub(dirs).glob(jsonl) { paths }
      mock(Dude::Transcript::Tally::Scanner).new { scanner }
    end

    it('scans with a Scanner') { scan }
  end
end
