require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/status_file'
require 'json'

describe Dude::StatusLine::StatusFile do
  include RR::DSL

  let(:dir) { '/fixture/dude' }
  let(:path) { '/fixture/dude/status.json' }

  describe '.load' do
    before do
      stub(File).exist?(path) { true }
      stub(JSON).load_file(path) { { 'base' => 10 } }
    end

    it 'returns the stored status' do
      expect(described_class.load(dir)).to eq('base' => 10)
    end

    context 'with no file' do
      before { stub(File).exist?(path) { false } }

      it 'returns an empty status' do
        expect(described_class.load(dir)).to eq({})
      end
    end

    context 'with a corrupt file' do
      before { stub(JSON).load_file(path) { raise JSON::ParserError, 'bad' } }

      it 'returns an empty status' do
        expect(described_class.load(dir)).to eq({})
      end
    end
  end

  describe '.home' do
    before { stub(Dir).home { '/fixture/home' } }

    it 'returns the claude folder of the user' do
      expect(described_class.home).to eq('/fixture/home/.claude')
    end
  end

  describe '.save' do
    before do
      stub(File).write(anything, anything)
      stub(File).rename(anything, anything)
    end

    it 'writes the status as JSON to a temp file' do
      mock(File).write(/status\.json\.tmp\./, '{"base":10}')
      described_class.save(dir, 'base' => 10)
    end

    it 'renames the temp file onto the status file' do
      mock(File).rename(anything, path)
      described_class.save(dir, 'base' => 10)
    end
  end
end
