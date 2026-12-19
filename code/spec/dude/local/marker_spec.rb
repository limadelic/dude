require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/marker'
require 'json'

describe Dude::Local::Marker do
  include RR::DSL

  let(:sut) { described_class.new(cache) }
  let(:cache) { '/zorb/session.clean.json' }
  let(:temp) { "/zorb/session.clean.json.#{Process.pid}.tmp" }
  let(:merged) { '2035-01-05T12:00:00.000Z' }
  let(:default) { '2026-12-19T19:16:12.262Z' }
  let(:text) { JSON.generate('merged' => merged, 'id-1' => 'ship') }
  let(:written) { [] }
  let(:renamed) { [] }
  let(:newest) { Time.utc(2035, 1, 7, 12) }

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

    context 'when the merged value is not a time' do
      let(:text) { JSON.generate('merged' => 'soon') }

      it 'uses the default time' do
        expect(sut.time).to eq(Time.parse(default))
      end
    end
  end

  describe '#kept' do
    it 'returns the merged key as it is stored' do
      expect(sut.kept).to eq('merged' => merged)
    end

    context 'when the cache file has no merged key' do
      let(:text) { JSON.generate('id-1' => 'ship') }

      it 'returns nothing' do
        expect(sut.kept).to eq({})
      end
    end
  end

  describe '#write' do
    it 'keeps the other keys and sets the merged time in UTC' do
      sut.write(newest)
      expect(written.last).to eq(
        'merged' => '2035-01-07T12:00:00.000Z', 'id-1' => 'ship'
      )
    end

    it 'renames the temp file over the cache file' do
      sut.write(newest)
      expect(renamed).to eq([[temp, cache]])
    end

    context 'when the cache file is missing' do
      let(:text) { raise Errno::ENOENT }

      it 'writes the merged key alone' do
        sut.write(newest)
        expect(written.last).to eq('merged' => '2035-01-07T12:00:00.000Z')
      end
    end

    context 'when the write fails' do
      before do
        stub(File).write(temp, anything) { raise Errno::ENOSPC }
      end

      it 'raises nothing' do
        expect { sut.write(newest) }.not_to raise_error
      end
    end
  end
end
