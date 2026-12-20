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
  let(:session_id) { 'S' }
  let(:base) { { 'base' => 80 } }
  let(:fifty) { (1..50).to_h { |number| ["session#{number}", base] } }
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

  describe '#base' do
    context 'without a cache file' do
      it 'is nil' do
        expect(sut.base(session_id)).to be_nil
      end
    end

    context 'when the cache file is broken' do
      before { write_cache('{"broken') }

      it 'is nil' do
        expect(sut.base(session_id)).to be_nil
      end
    end

    context 'with a stored base' do
      before { write_cache(JSON.generate(session_id => base)) }

      it 'is the stored base' do
        expect(sut.base(session_id)).to eq(80)
      end
    end

    context 'with an old style entry' do
      before do
        write_cache(
          JSON.generate(
            session_id => {
              'offset' => 5,
              'base' => 80
            }
          )
        )
      end

      it 'is nil' do
        expect(sut.base(session_id)).to be_nil
      end
    end

    context 'with an entry that has no base' do
      before { write_cache(JSON.generate(session_id => { 'offset' => 5 })) }

      it 'is nil' do
        expect(sut.base(session_id)).to be_nil
      end
    end

    context 'with a base that is text' do
      before { write_cache(JSON.generate(session_id => { 'base' => '80' })) }

      it 'is nil' do
        expect(sut.base(session_id)).to be_nil
      end
    end
  end

  describe '#store' do
    context 'with a new session' do
      it 'writes the base of the session' do
        sut.store(session_id, 80)
        expect(stored).to eq(session_id => base)
      end
    end

    context 'when the cache holds 50 sessions' do
      before { write_cache(JSON.generate(fifty)) }

      it 'keeps the 50 most recent sessions' do
        sut.store('new', 80)
        expect(stored.keys).to eq(fifty.keys.drop(1) + ['new'])
      end

      it 'moves a session stored again to the end' do
        sut.store('session1', 10)
        expect(stored.keys).to eq(fifty.keys.rotate)
      end
    end
  end

  describe '#clear' do
    before { write_cache(JSON.generate(session_id => base, 'other' => base)) }

    it 'removes the base of the session' do
      sut.clear(session_id)
      expect(sut.base(session_id)).to be_nil
    end

    it 'keeps the base of other sessions' do
      sut.clear(session_id)
      expect(sut.base('other')).to eq(80)
    end
  end
end
