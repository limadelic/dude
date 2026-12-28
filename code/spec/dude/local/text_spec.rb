require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/text'

module Dude
  module Local
    describe Text do
      let(:sut) { described_class }
      let(:file) { '/fixture/silo/CLAUDE.local.md' }

      describe '.exist?' do
        before { stub(Files).exist?(file) { true } }

        it 'exists when the file is there' do
          expect(sut.exist?(file)).to be(true)
        end

        context 'with no file' do
          before { stub(Files).exist?(file) { false } }

          it 'takes false from the disk' do
            expect(sut.exist?(file)).to be(false)
          end
        end
      end

      describe '.read' do
        before { stub(Files).text(file) { 'rules' } }

        it 'takes the content of the file' do
          expect(sut.read(file)).to eq('rules')
        end

        context 'with a bad byte in a US-ASCII file' do
          let(:raw) { "luz 🌞 \xFF".dup.force_encoding('US-ASCII') }
          let(:want) { 'luz 🌞 �' }

          before { stub(Files).text(file) { raw } }

          it 'scrubs the bad byte' do
            expect(sut.read(file)).to eq(want)
          end
        end

        context 'when the file cannot be read' do
          before { stub(Files).text(file) { nil } }

          it 'takes an empty text' do
            expect(sut.read(file)).to eq('')
          end
        end
      end
    end
  end
end
