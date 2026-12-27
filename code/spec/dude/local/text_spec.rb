require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/text'

describe Dude::Local::Text do
  include RR::DSL

  let(:sut) { described_class }
  let(:file) { '/fixture/silo/CLAUDE.local.md' }

  describe '.exist?' do
    before { mock(File).exist?(file) { true } }

    it('asks the disk') { expect(sut.exist?(file)).to be(true) }
  end

  describe '.read' do
    before { stub(File).read(file) { 'rules' } }

    it 'takes the content of the file' do
      expect(sut.read(file)).to eq('rules')
    end

    it 'takes a bad byte and a plain locale' do
      raw = "luz 🌞 \xFF".dup.force_encoding('US-ASCII')
      stub(File).read(file) { raw }
      expect(sut.read(file)).to eq('luz 🌞 �')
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
