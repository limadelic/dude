require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/text'

module Dude
  module Local
    describe Text do
      let(:file) { '/fixture/silo/CLAUDE.local.md' }

      describe '.read' do
        before { stub(Files).text(file) { 'rules' } }

        it 'takes the content of the file' do
          expect(Text.read(file)).to eq('rules')
        end

        context 'with a bad byte in a US-ASCII file' do
          let(:raw) { "luz 🌞 \xFF".dup.force_encoding('US-ASCII') }
          let(:want) { 'luz 🌞 �' }

          before { stub(Files).text(file) { raw } }

          it 'scrubs the bad byte' do
            expect(Text.read(file)).to eq(want)
          end
        end

        context 'when the file cannot be read' do
          before { stub(Files).text(file) { nil } }

          it 'takes an empty text' do
            expect(Text.read(file)).to eq('')
          end
        end
      end

      describe '.write' do
        before { mock(Files).write(file, want) }

        context 'with an empty first line' do
          let(:text) { "\n# a\n" }
          let(:want) { "# a\n" }

          it('drops it') { Text.write(file, text) }
        end

        context 'with an empty last line' do
          let(:text) { "# a\n\n" }
          let(:want) { "# a\n" }

          it('drops it') { Text.write(file, text) }
        end

        context 'with an empty line between sections' do
          let(:text) { "# a\n\n## b\n" }
          let(:want) { text }

          it('keeps it') { Text.write(file, text) }
        end

        context 'with an empty text' do
          let(:text) { '' }
          let(:want) { '' }

          it('stays empty') { Text.write(file, text) }
        end
      end
    end
  end
end
