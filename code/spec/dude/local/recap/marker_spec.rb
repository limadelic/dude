require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/marker'
require 'json'

describe Dude::Local::Recap::Marker do
  include RR::DSL

  let(:sut) { described_class.new(cache) }
  let(:cache) { '/zorb/session.clean.json' }
  let(:temp) { "/zorb/session.clean.json.#{Process.pid}.tmp" }
  let(:merged) { '2035-01-05T12:00:00.000Z' }
  let(:stamp) { '2035-01-07T12:00:00.000Z' }
  let(:default) { '2026-12-19T19:16:12.262Z' }
  let(:newest) { Time.new(2035, 1, 7, 13, 0, 0, '+01:00') }
  let(:text) { JSON.generate('merged' => merged, 'id-1' => 'ship') }
  let(:written) { [] }
  let(:renamed) { [] }

  before do
    stub(File).read(cache) { text }
    stub(File).write(temp, anything) { |_, data| written << JSON.parse(data) }
    stub(File).rename(temp, cache) { |*paths| renamed << paths }
  end

  describe '#time' do
    it 'reads the merged time of the cache file' do
      expect(sut.time).to eq(Time.parse(merged))
    end

    context 'when the cache file has no merged key' do
      let(:text) { JSON.generate('id-1' => 'ship') }

      it 'uses the default time' do
        expect(sut.time).to eq(Time.parse(default))
      end
    end

    context 'when the cache file is missing' do
      let(:text) { raise Errno::ENOENT }

      it 'uses the default time' do
        expect(sut.time).to eq(Time.parse(default))
      end
    end

    context 'when the cache file is not JSON' do
      let(:text) { 'soon' }

      it 'uses the default time' do
        expect(sut.time).to eq(Time.parse(default))
      end
    end

    context 'when the merged value is not a time' do
      let(:text) { JSON.generate('merged' => 'soon') }

      it 'uses the default time' do
        expect(sut.time).to eq(Time.parse(default))
      end
    end

    context 'when the merged value is a number' do
      let(:text) { JSON.generate('merged' => 5) }

      it 'uses the default time' do
        expect(sut.time).to eq(Time.parse(default))
      end
    end
  end

  describe '#write' do
    before { sut.write(newest) }

    it 'keeps the other keys' do
      expect(written.last).to eq('merged' => stamp, 'id-1' => 'ship')
    end

    it 'sets the merged time in UTC' do
      expect(written.last['merged']).to eq(stamp)
    end

    it 'renames the temp file over the cache file' do
      expect(renamed).to eq([[temp, cache]])
    end

    context 'when the cache file is missing' do
      let(:text) { raise Errno::ENOENT }

      it 'writes the merged key alone' do
        expect(written.last).to eq('merged' => stamp)
      end
    end

    context 'when the cache file is not a hash' do
      let(:text) { '[1]' }

      it 'writes the merged key alone' do
        expect(written.last).to eq('merged' => stamp)
      end
    end
  end

  describe '#write when the file cannot be written' do
    before { stub(File).write(temp, anything) { raise Errno::ENOSPC } }

    it 'returns nil' do
      expect(sut.write(newest)).to be_nil
    end
  end
end
