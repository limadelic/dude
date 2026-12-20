require 'json'
require 'tmpdir'
require 'fileutils'
require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/context_base'

describe Dude::StatusLine::ContextBase do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = dir
      with_home { example.run }
    end
  end

  let(:sut) { described_class.new(session) }
  let(:session) { { 'session_id' => 'S' } }
  let(:half) { 50 }
  let(:big) { 90 }
  let(:small) { 10 }
  let(:cache_path) { File.join(Dir.home, '.claude/dude/context_base.json') }

  def with_home
    home = ENV['HOME']
    ENV['HOME'] = File.join(@dir, 'home')
    yield
  ensure
    ENV['HOME'] = home
  end

  def tick(usage, session_id = 'S')
    allow(Dude::StatusLine::ContextPercentage).to receive(:new)
      .and_return(double('percentage', value: usage))
    described_class.new('session_id' => session_id).percentage
  end

  def write_cache(entries)
    FileUtils.mkdir_p(File.dirname(cache_path))
    File.write(cache_path, JSON.generate(entries))
  end

  describe '#percentage' do
    context 'on the first tick of a session' do
      it 'is the usage of the tick' do
        expect(tick(half)).to eq(half)
      end
    end

    context 'when a later tick of the session has more usage' do
      before { tick(half) }

      it 'keeps the base' do
        expect(tick(big)).to eq(half)
      end
    end

    context 'when a later tick of the session has less usage' do
      before { tick(half) }

      it 'keeps the base' do
        expect(tick(small)).to eq(half)
      end
    end

    context 'when a third tick of the session has more usage again' do
      before do
        tick(half)
        tick(small)
      end

      it 'keeps the first base' do
        expect(tick(big)).to eq(half)
      end
    end

    context 'when the base of the session was cleared' do
      before do
        tick(half)
        Dude::StatusLine::ContextBaseCache.new.clear('S')
      end

      it 'takes the usage of the next tick as the base' do
        expect(tick(small)).to eq(small)
      end
    end

    context 'when a new session id ticks' do
      before { tick(half) }

      it 'gives the new session its own base' do
        expect(tick(big, 'T')).to eq(big)
      end
    end

    context 'with an old style entry for the session' do
      before { write_cache('S' => { 'offset' => 5, 'base' => 80 }) }

      it 'takes the usage of the tick as the base' do
        expect(tick(half)).to eq(half)
      end
    end

    context 'with an entry that has no base' do
      before { write_cache('S' => { 'offset' => 5 }) }

      it 'takes the usage of the tick as the base' do
        expect(tick(half)).to eq(half)
      end
    end
  end
end
