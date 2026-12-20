require 'json'
require 'tmpdir'
require 'fileutils'
require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/context_base_cache'

describe Dude::StatusLine::ContextBaseCache do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = dir
      with_home { example.run }
    end
  end

  let(:sut) { described_class.new }
  let(:transcript) { '/made/up/session.jsonl' }
  let(:entry) { { 'offset' => 120, 'base' => 83_500 } }
  let(:other) { { 'offset' => 5, 'base' => nil } }
  let(:fifty) do
    (1..50).to_h { |number| ["session#{number}.jsonl", entry] }
  end
  let(:cache_path) { File.join(Dir.home, '.claude/dude/context_base.json') }

  def with_home
    home = ENV['HOME']
    ENV['HOME'] = File.join(@dir, 'home')
    yield
  ensure
    ENV['HOME'] = home
  end

  def write_cache(content)
    FileUtils.mkdir_p(File.dirname(cache_path))
    File.write(cache_path, content)
  end

  def stored
    JSON.parse(File.read(cache_path))
  end

  describe '#entry' do
    context 'without a cache file' do
      it 'is nil' do
        expect(sut.entry(transcript)).to be_nil
      end
    end

    context 'when the cache file is broken' do
      before { write_cache('{"broken') }

      it 'is nil' do
        expect(sut.entry(transcript)).to be_nil
      end
    end

    context 'with a stored entry' do
      before { write_cache(JSON.generate(transcript => entry)) }

      it 'is the stored entry' do
        expect(sut.entry(transcript)).to eq(entry)
      end
    end
  end

  describe '#store' do
    context 'with a new transcript' do
      it 'writes the entry' do
        sut.store(transcript, entry)
        expect(stored).to eq(transcript => entry)
      end
    end

    context 'when the entry is unchanged' do
      let(:pretty) { JSON.pretty_generate(transcript => entry) }

      before { write_cache(pretty) }

      it 'does not rewrite the cache file' do
        sut.store(transcript, entry)
        expect(File.read(cache_path)).to eq(pretty)
      end
    end

    context 'when the cache holds 50 transcripts' do
      before { write_cache(JSON.generate(fifty)) }

      it 'keeps the 50 most recent transcripts' do
        sut.store(transcript, entry)
        expect(stored.keys).to eq(fifty.keys.drop(1) + [transcript])
      end

      it 'moves a transcript stored again to the end' do
        sut.store('session1.jsonl', other)
        expect(stored.keys).to eq(fifty.keys.rotate)
      end
    end
  end
end
