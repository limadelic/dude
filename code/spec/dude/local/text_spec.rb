require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/text'

describe Dude::Local::Text do
  include RR::DSL

  let(:sut) { described_class }
  let(:file) { '/fixture/silo/CLAUDE.local.md' }

  describe '.read' do
    before { stub(File).read(file) { 'rules' } }

    it 'takes the content of the file' do
      expect(sut.read(file)).to eq('rules')
    end

    context 'when the file cannot be read' do
      before { stub(File).read(file) { raise Errno::EACCES } }

      it 'takes an empty text' do
        expect(sut.read(file)).to eq('')
      end
    end

    context 'when the file is missing' do
      before { stub(File).read(file) { raise Errno::ENOENT } }

      it 'takes an empty text' do
        expect(sut.read(file)).to eq('')
      end
    end
  end
end
