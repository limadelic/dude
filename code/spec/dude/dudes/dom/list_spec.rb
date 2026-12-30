require_relative '../../../spec_helper'
require 'dude/dudes/dom/list'

module Dude
  module Dudes
    describe Dom::List do
      let(:sut) { described_class.new(store, dudes, selection) }
      let(:store) { Object.new }
      let(:dudes) { Object.new }
      let(:selection) { Object.new }
      let(:hidden) { [] }
      let(:doms) do
        [
          { 'name' => 'dude', 'label' => '~/dom/dude🎳' },
          { 'name' => 'rec', 'label' => '~/dom/rec🔴' }
        ]
      end
      let(:counts) { { 'dude' => 6, 'rec' => 27 } }

      before do
        stub(store).load { doms }
        stub(dudes).counts { counts }
        stub(selection).keep?('dude') { !hidden.include?('dude') }
        stub(selection).keep?('rec') { !hidden.include?('rec') }
        stub(selection).keep?('fig') { !hidden.include?('fig') }
        stub(selection).keep?('fig ⑂ dew') { !hidden.include?('fig ⑂ dew') }
        stub(selection).keep?('fig ⑂ feat') { !hidden.include?('fig ⑂ feat') }
        stub(selection).keep?('fig ⑂ reed') { !hidden.include?('fig ⑂ reed') }
        stub(selection).keep?('elm') { !hidden.include?('elm') }
        stub(selection).keep?('elm ⑂ cut') { !hidden.include?('elm ⑂ cut') }
        stub(selection).keep?('oak') { !hidden.include?('oak') }
        stub(selection).keep?('oak ⑂ ash') { !hidden.include?('oak ⑂ ash') }
        stub(selection).keep?('ghost ⑂ x') { !hidden.include?('ghost ⑂ x') }
      end

      describe '#call' do
        it 'prints the emoji, name and row count of each dom in roster order' do
          expect(sut.call).to eq("🎳 dude  6\n🔴 rec  27")
        end

        context 'when a dom has no rows' do
          let(:counts) { { 'dude' => 6, 'rec' => 0 } }

          it 'prints a zero count for it' do
            expect(sut.call).to eq("🎳 dude 6\n🔴 rec  0")
          end
        end

        context 'when a dom has no label' do
          let(:doms) { [{ 'name' => 'dude' }] }
          let(:counts) { { 'dude' => 3 } }

          it 'prints the name without a leading space' do
            expect(sut.call).to eq('dude 3')
          end
        end

        context 'when a dom has no count' do
          let(:doms) { [{ 'name' => 'dude' }] }
          let(:counts) { {} }

          it 'prints a blank count for it' do
            expect(sut.call).to eq('dude ')
          end
        end

        context 'when a dom is removed' do
          let(:doms) do
            [{ 'name' => 'rec', 'label' => '~/dom/rec🔴', 'removed' => true }]
          end
          let(:counts) { { 'rec' => 27 } }

          it 'prints the line struck' do
            expect(sut.call).to eq("\e[2;9m🔴 rec 27\e[0m")
          end
        end

        context 'when the parent of a shown fork is removed' do
          let(:doms) do
            [
              { 'name' => 'fig', 'label' => '~/dom/fig🔴', 'removed' => true },
              {
                'name' => 'fig ⑂ feat', 'label' => '~/dom/fig🔴',
                'removed' => true
              }
            ]
          end
          let(:counts) { { 'fig' => 4, 'fig ⑂ feat' => 3 } }

          let(:tree) { "\e[2;9m🔴 fig  4\e[0m\n\e[2;9m└─ feat 3\e[0m" }

          it 'prints the fork struck under its struck parent' do
            expect(sut.call).to eq(tree)
          end
        end

        context 'when the parent of a shown fork is removed and not shown' do
          let(:hidden) { ['fig'] }
          let(:doms) do
            [
              { 'name' => 'fig', 'label' => '~/dom/fig🔴', 'removed' => true },
              {
                'name' => 'fig ⑂ feat', 'label' => '~/dom/fig🔴',
                'removed' => true
              }
            ]
          end
          let(:counts) { { 'fig' => 4, 'fig ⑂ feat' => 3 } }

          let(:tree) { "\e[2;9m🔴 fig  4\e[0m\n\e[2;9m└─ feat 3\e[0m" }

          it 'prints the parent header struck' do
            expect(sut.call).to eq(tree)
          end
        end

        context 'when a removed fork has a live parent that is not shown' do
          let(:hidden) { ['fig'] }
          let(:doms) do
            [
              { 'name' => 'fig', 'label' => '~/dom/fig🔴' },
              {
                'name' => 'fig ⑂ feat', 'label' => '~/dom/fig🔴',
                'removed' => true
              }
            ]
          end
          let(:counts) { { 'fig' => 4, 'fig ⑂ feat' => 3 } }

          it 'prints the parent header plain and the fork struck' do
            expect(sut.call).to eq("🔴 fig  4\n\e[2;9m└─ feat 3\e[0m")
          end
        end

        context 'when a fork has its parent in the list' do
          let(:doms) do
            [
              { 'name' => 'fig', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ dew', 'label' => '~/dom/fig🔴' }
            ]
          end
          let(:counts) { { 'fig' => 4, 'fig ⑂ dew' => 4 } }

          it 'prints the fork under its parent with a last branch mark' do
            expect(sut.call).to eq("🔴 fig 4\n└─ dew 4")
          end
        end

        context 'when a fork is listed before its parent' do
          let(:doms) do
            [
              { 'name' => 'fig ⑂ dew', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig', 'label' => '~/dom/fig🔴' }
            ]
          end
          let(:counts) { { 'fig' => 4, 'fig ⑂ dew' => 4 } }

          it('keeps store order') do
            expect(sut.call).to eq("└─ dew 4\n🔴 fig 4")
          end
        end

        context 'when a parent has three forks in the list' do
          let(:doms) do
            [
              { 'name' => 'fig', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ dew', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ feat', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ reed', 'label' => '~/dom/fig🔴' }
            ]
          end
          let(:counts) do
            {
              'fig' => 4, 'fig ⑂ dew' => 4, 'fig ⑂ feat' => 5,
              'fig ⑂ reed' => 2
            }
          end

          it 'prints a middle branch mark for each fork but the last' do
            expect(sut.call).to eq("🔴 fig  4\n├─ dew  4\n├─ feat 5\n└─ reed 2")
          end
        end

        context 'when two parents have forks in the list' do
          let(:doms) do
            [
              { 'name' => 'fig', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ dew', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ feat', 'label' => '~/dom/fig🔴' },
              { 'name' => 'oak', 'label' => '~/dom/oak🌳' },
              { 'name' => 'oak ⑂ ash', 'label' => '~/dom/oak🌳' }
            ]
          end
          let(:counts) do
            {
              'fig' => 4,
              'fig ⑂ dew' => 4,
              'fig ⑂ feat' => 5,
              'oak' => 13,
              'oak ⑂ ash' => 1
            }
          end

          let(:lines) do
            "🔴 fig   4\n├─ dew   4\n└─ feat  5\n🌳 oak  13\n└─ ash   1"
          end

          it('marks the last fork of each parent') do
            expect(sut.call).to eq(lines)
          end
        end

        context 'when the last fork of a parent is hidden' do
          let(:hidden) { ['fig ⑂ reed'] }
          let(:doms) do
            [
              { 'name' => 'fig', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ dew', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ feat', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ reed', 'label' => '~/dom/fig🔴' }
            ]
          end
          let(:counts) { { 'fig' => 4, 'fig ⑂ dew' => 4, 'fig ⑂ feat' => 5 } }

          it 'prints the last shown fork with the last branch mark' do
            expect(sut.call).to eq("🔴 fig  4\n├─ dew  4\n└─ feat 5")
          end
        end

        context 'when the parent of a fork is not shown' do
          let(:hidden) { ['fig'] }
          let(:doms) do
            [
              { 'name' => 'fig', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ feat', 'label' => '~/dom/fig🔴' }
            ]
          end
          let(:counts) { { 'fig' => 4, 'fig ⑂ feat' => 3 } }

          it 'prints the parent as a header over the fork' do
            expect(sut.call).to eq("🔴 fig  4\n└─ feat 3")
          end
        end

        context 'when the parent of a fork is not in the list' do
          let(:doms) { [{ 'name' => 'ghost ⑂ x', 'label' => '~/dom/ghost' }] }
          let(:counts) { { 'ghost ⑂ x' => 0 } }

          it 'prints the fork under its parent name header' do
            expect(sut.call).to eq("ghost  \n└─ x     0")
          end
        end

        context 'when two forks have a parent that is not shown' do
          let(:hidden) { ['fig'] }
          let(:doms) do
            [
              { 'name' => 'fig', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ dew', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ feat', 'label' => '~/dom/fig🔴' }
            ]
          end
          let(:counts) { { 'fig' => 4, 'fig ⑂ dew' => 4, 'fig ⑂ feat' => 5 } }

          it 'prints the parent header once' do
            expect(sut.call).to eq("🔴 fig  4\n├─ dew  4\n└─ feat 5")
          end
        end

        context 'when one fork has its parent shown and one does not' do
          let(:hidden) { ['elm'] }
          let(:doms) do
            [
              { 'name' => 'fig', 'label' => '~/dom/fig🔴' },
              { 'name' => 'fig ⑂ dew', 'label' => '~/dom/fig🔴' },
              { 'name' => 'elm', 'label' => '~/dom/elm🌳' },
              { 'name' => 'elm ⑂ cut', 'label' => '~/dom/elm🌳' }
            ]
          end
          let(:counts) do
            { 'fig' => 4, 'fig ⑂ dew' => 4, 'elm' => 3, 'elm ⑂ cut' => 3 }
          end

          it 'prints the orphan fork under a header of its parent' do
            expect(sut.call).to eq("🔴 fig 4\n└─ dew 4\n🌳 elm 3\n└─ cut 3")
          end
        end

        context 'when the selection keeps one dom' do
          let(:hidden) { ['dude'] }

          it 'prints only the kept dom, with widths of its row' do
            expect(sut.call).to eq('🔴 rec 27')
          end
        end

        context 'when the selection keeps no dom' do
          let(:hidden) { %w[dude rec] }

          it 'prints nothing' do
            expect(sut.call).to eq('')
          end
        end
      end

      describe 'the defaults' do
        context 'when the store is left out' do
          let(:sut) { described_class.new }

          before do
            mock(Dom::Store).new { store }
            stub(Lists::List).new { dudes }
            stub(Dom::Selection).new([]) { selection }
          end

          it 'takes the store class' do
            expect(sut.call).to eq("🎳 dude  6\n🔴 rec  27")
          end
        end

        context 'when the dudes are left out' do
          let(:sut) { described_class.new(store) }

          before do
            mock(Lists::List).new { dudes }
            stub(Dom::Selection).new([]) { selection }
          end

          it 'takes the dudes class' do
            expect(sut.call).to eq("🎳 dude  6\n🔴 rec  27")
          end
        end

        context 'when the selection is left out' do
          let(:sut) { described_class.new(store, dudes) }

          before { mock(Dom::Selection).new([]) { selection } }

          it 'takes the selection of no terms' do
            expect(sut.call).to eq("🎳 dude  6\n🔴 rec  27")
          end
        end
      end
    end
  end
end
