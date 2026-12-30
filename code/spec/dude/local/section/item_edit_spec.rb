require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/section/item_edit'

module Dude
  module Local
    describe Section::ItemEdit do
      let(:text) { "# lark\n\n## Todo\n\n- grow\n  and slow\n- call\n- done\n" }
      let(:sut) { described_class.new(text, 'Todo') }
      let(:kept) { "# lark\n\n## Todo\n\n- grow\n  and slow\n- done\n" }
      let(:plan) do
        "## Rules\n\n- keep it\n\n## Todo\n\n- grow\n\n## Plans\n\n- book\n"
      end
      let(:plan_cut) do
        "## Rules\n\n- keep it\n\n## Todo\n\n\n## Plans\n\n- book\n"
      end
      let(:keyed) do
        described_class.new("## Todo\n\n- key: old words\n- call\n", 'Todo')
      end
      let(:keyed_new) { "## Todo\n\n- key: new words\n- call\n" }
      let(:whole) do
        described_class.new("## Todo\n\n- grow\n  and slow\n", 'Todo')
      end
      let(:whole_new) { "## Todo\n\n- climb\n  and slow\n" }
      let(:plain) { described_class.new("## Todo\nplain\n", 'Todo') }

      describe '#cut' do
        it 'drops the numbered items with their rows' do
          expect(sut.cut([1, 3])).to eq("# lark\n\n## Todo\n\n- call\n")
        end

        it 'cuts a number given two times once' do
          expect(sut.cut([2, 2])).to eq(kept)
        end

        it 'keeps the lines of the other sections' do
          expect(described_class.new(plan, 'Todo').cut([1])).to eq(plan_cut)
        end
      end

      describe '#change' do
        it 'changes the words of a keyed item and keeps its key' do
          expect(keyed.change(1, 'new words')).to eq(keyed_new)
        end

        it 'changes the whole text of an item with no key' do
          expect(whole.change(1, 'climb')).to eq(whole_new)
        end
      end

      describe '#missing' do
        it 'names the first number that is not in the list' do
          expect(sut.missing([1, 9, 10])).to eq(9)
        end

        it 'names a number of a section with no items' do
          expect(plain.missing([1])).to eq(1)
        end

        it 'names zero as not in the list' do
          expect(sut.missing([0])).to eq(0)
        end

        it 'finds no number when all are in the list' do
          expect(sut.missing([1, 2, 3])).to be_nil
        end
      end
    end
  end
end
