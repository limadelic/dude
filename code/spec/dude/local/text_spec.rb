require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/text'

describe Dude::Local::Text do
  include RR::DSL

  let(:sut) { described_class }
  let(:file) { '/fixture/silo/CLAUDE.local.md' }

  describe '.exist?' do
    before { stub(File).exist?(file) { true } }

    it 'exists when the file is there' do
      expect(sut.exist?(file)).to be(true)
    end

    context 'with no file' do
      before { stub(File).exist?(file) { false } }

      it 'takes false from the disk' do
        expect(sut.exist?(file)).to be(false)
      end
    end
  end

  describe '.read' do
    before { stub(File).read(file) { 'rules' } }

    it 'takes the content of the file' do
      expect(sut.read(file)).to eq('rules')
    end

    context 'with a bad byte in a US-ASCII file' do
      let(:raw) { "luz 🌞 \xFF".dup.force_encoding('US-ASCII') }
      let(:want) { 'luz 🌞 �' }

      before { stub(File).read(file) { raw } }

      it 'scrubs the bad byte' do
        expect(sut.read(file)).to eq(want)
      end
    end

    [Errno::EACCES, Errno::ENOENT].each do |error|
      context "when the file raises #{error}" do
        before { stub(File).read(file) { raise error } }

        it 'takes an empty text' do
          expect(sut.read(file)).to eq('')
        end
      end
    end
  end
end
