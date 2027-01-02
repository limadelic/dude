require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/items'

module Dude
  module Local
    describe Section::Items do
      let(:sut) { described_class.new(lines) }
      let(:lines) { ["- grow\n", "- call\n"] }

      describe '#numbered' do
        it 'numbers the items from 1 and drops the mark' do
          expect(sut.numbered).to eq(["1  grow\n", "2  call\n"])
        end

        context 'with ten items' do
          let(:lines) { Array.new(10) { "- a\n" } }

          it 'pads the numbers left to the width of the largest' do
            expect(sut.numbered.first).to eq("1   a\n")
          end
        end

        context 'with a row under an item' do
          let(:lines) { ["- grow\n", "  and slow\n"] }

          it 'stands the row under the text of the item' do
            expect(sut.numbered).to eq(["1  grow\n", "   and slow\n"])
          end
        end

        context 'with a blank row' do
          let(:lines) { ["- grow\n", "\n", "- call\n"] }

          it 'keeps the blank row as it is' do
            expect(sut.numbered).to eq(["1  grow\n", "\n", "2  call\n"])
          end
        end

        context 'with an indented blank row under an item' do
          let(:lines) { ["- grow\n", "  \n"] }
          let(:act) { sut.numbered }
          let(:rows) { ["1  grow\n", "  \n"] }

          it('keeps the indented blank row as is') { expect(act).to eq(rows) }
        end

        context 'with a row of plain text after an item' do
          let(:lines) { ["- grow\n", "plain\n"] }

          it 'prints that row as it is' do
            expect(sut.numbered).to eq(["1  grow\n", "plain\n"])
          end
        end

        context 'with a row of plain text after a blank row' do
          let(:lines) { ["- grow\n", "\n", "plain\n", "- call\n"] }
          let(:numbered) { ["1  grow\n", "\n", "plain\n", "2  call\n"] }

          it('keeps the text') { expect(sut.numbered).to eq(numbered) }
        end

        context 'with text before the first item' do
          let(:lines) { ["plain\n", "- grow\n"] }

          it 'prints that text with no number' do
            expect(sut.numbered).to eq(["plain\n", "1  grow\n"])
          end
        end

        context 'with no item' do
          let(:lines) { ["plain\n"] }

          it 'prints the lines as they are' do
            expect(sut.numbered).to eq(["plain\n"])
          end
        end
      end

      describe '#items' do
        it 'holds each item with its rows' do
          expect(sut.items).to eq([["- grow\n"], ["- call\n"]])
        end
      end
    end
  end
end
