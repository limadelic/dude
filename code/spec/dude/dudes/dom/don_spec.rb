require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/dom/don'

module Dude
  module Dudes
    module Dom
      describe Don do
        let(:sut) { described_class.new('fig') }
        let(:file) { 'fig/CLAUDE.md' }
        let(:exists) { true }
        let(:text) { '' }

        before do
          stub(Files).exist?(file) { exists }
          stub(Files).text(file) { text }
        end

        describe '#name' do
          context 'when the table has a don row' do
            let(:text) { "| silo | role |\n| @fig | don |\n" }

            it 'takes the don from the row' do
              expect(sut.name).to eq('fig')
            end
          end

          context 'when the header names a don' do
            let(:text) { "# Fig\n\nDon: @fig\n" }

            it 'takes the don from the header' do
              expect(sut.name).to eq('fig')
            end
          end

          context 'when the row and the header both name a don' do
            let(:text) { "Dom::Don: @header\n\n| @row | don |\n" }

            it 'takes the row over the header' do
              expect(sut.name).to eq('row')
            end
          end

          context 'when the row is not at the start of a line' do
            let(:text) { "x | @fig | don |\n" }

            it 'gives nil' do
              expect(sut.name).to be_nil
            end
          end

          context 'when the header is not at the start of a line' do
            let(:text) { "Not Dom::Don: @fig\n" }

            it 'gives nil' do
              expect(sut.name).to be_nil
            end
          end

          context 'when the row has another word after don' do
            let(:text) { "| @fig | donkey |\n" }

            it 'gives nil' do
              expect(sut.name).to be_nil
            end
          end

          context 'when there is no CLAUDE.md' do
            let(:exists) { false }

            it 'gives nil' do
              expect(sut.name).to be_nil
            end
          end

          context 'when CLAUDE.md names no don' do
            let(:text) { "# Fig\n\nNo don here.\n" }

            it 'gives nil' do
              expect(sut.name).to be_nil
            end
          end
        end
      end
    end
  end
end
