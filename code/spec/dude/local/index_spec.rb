require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/index'

describe Dude::Local::Index do
  let(:sut) { described_class.new(text) }
  let(:text) { "# Locals\n\n- pro: #{entry}\n" }

  describe '.local?' do
    it 'is false for plain words' do
      expect(described_class.local?('Pro work goes here.')).to be false
    end

    it 'is true for a path ending in md' do
      expect(described_class.local?('pro/CLAUDE.local.md')).to be true
    end

    it 'is false for a path not ending in md' do
      expect(described_class.local?('pro/notes.txt')).to be false
    end
  end

  describe '#locals' do
    context 'when the row is plain words' do
      let(:entry) { 'Pro work goes here.' }

      it 'holds no local' do
        expect(sut.locals).to eq({})
      end
    end

    context 'when the row is a path ending in md' do
      let(:entry) { 'pro/CLAUDE.local.md' }

      it 'holds the row' do
        expect(sut.locals).to eq('pro' => entry)
      end
    end
  end

  describe '#non_path' do
    context 'when the row is a path not ending in md' do
      let(:entry) { 'pro/notes.txt' }

      it 'names the row key' do
        expect(sut.non_path(['pro'])).to eq('pro')
      end
    end
  end
end
