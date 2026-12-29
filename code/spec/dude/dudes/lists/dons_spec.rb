require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/dons'

module Dude
  module Dudes
    module Lists
      describe Dons do
        let(:sut) { described_class.new(registry, parked, parentage, names) }
        let(:registry) { Object.new }
        let(:parked) { Object.new }
        let(:parentage) { Object.new }
        let(:names) { Object.new }
        let(:parked_rows) { {} }
        let(:roster) { { 'ox' => {}, 'ox ⑂ live' => {}, 'ox ⑂ gone' => {} } }
        let(:rows) { [{ 'name' => 'ox ⑂ live' }] }

        before do
          stub(parked).read { parked_rows }
          stub(parentage).fork? { |name| name.include?('⑂') }
        end

        describe '#don' do
          before { mock(names).call('beta') { 'ox' } }

          it('gives the don') do
            expect(sut.don({ 'name' => 'beta' })).to eq('ox')
          end
        end

        describe '#lines' do
          let(:lines) { sut.lines(doms, rows, colors, name, kept) }
          let(:doms) do
            [
              { 'name' => 'beta', 'label' => '~/dom/beta🎳' },
              { 'name' => 'alpha', 'label' => '~/dom/alpha🐶' }
            ]
          end
          let(:colors) { Object.new }
          let(:name) { nil }
          let(:kept) { Object.new }
          let(:taken) { [] }
          let(:don) { 'ox' }
          let(:removed) { [] }

          before do
            stub(kept).call { |don, dom| !taken.include?([don, dom]) }
            stub(names).call { |dom| { 'beta' => don }.fetch(dom, dom) }
            stub(registry).removed { removed }
            stub(registry).roster { roster }
            stub(colors).roster_line { |dude, _data, _live| "  #{dude}" }
          end

          it 'gives the emoji and the don of each dom, in dom order' do
            expect(lines).to eq("🎳 ox\n🐶 alpha")
          end

          context 'with a dom name' do
            let(:name) { 'alpha' }

            it('gives only that dom') { expect(lines).to eq('🐶 alpha') }
          end

          context 'when the don is a live fork' do
            let(:don) { 'ox ⑂ live' }

            it('gives its line') { expect(lines).to eq("🎳 ox ⑂ live\n🐶 alpha") }

            context 'when the filter takes that don of that dom' do
              let(:taken) { [['ox ⑂ live', 'beta']] }

              it('gives no line for it') { expect(lines).to eq('🐶 alpha') }
            end
          end

          context 'when the don is a gone fork' do
            let(:don) { 'ox ⑂ gone' }

            it('gives no line for it') { expect(lines).to eq('🐶 alpha') }

            context 'when it has a red session on record' do
              let(:roster) { { don => { 'id' => 'gone1' } } }

              before do
                dont_allow(colors).roster_line(don, { 'id' => 'gone1' }, nil)
              end

              it('does not paint it') { expect(lines).to eq('🐶 alpha') }
            end
          end

          context 'when the don is removed' do
            let(:removed) { ['ox'] }

            it('gives no line for it') { expect(lines).to eq('🐶 alpha') }
          end

          context 'when no don has a live row' do
            let(:doms) { super() + [{ 'name' => 'delta', 'emoji' => '🌊' }] }
            let(:roster) do
              { 'ox' => { 'id' => 'o1' }, 'alpha' => {}, 'delta' => {} }
            end
            let(:struck) do
              "🎳 \e[2;9mox\e[0m\n🐶 \e[2;9malpha\e[0m\n🌊 \e[2;9mdelta\e[0m"
            end

            before do
              roster.each do |dude, data|
                mock(colors).roster_line(dude, data, nil) do
                  "  \e[2;9m#{dude}\e[0m"
                end
              end
            end

            it('strikes each one, in dom order') { expect(lines).to eq(struck) }
          end

          context 'when the session of the don is red' do
            let(:name) { 'beta' }
            let(:roster) { { 'ox' => { 'id' => 's1' } } }
            let(:rows) do
              [{ 'name' => 'elk' }, { 'name' => 'ox', 'pid' => 4001 }]
            end
            let(:data) { roster['ox'] }
            let(:live) { rows.last }

            before do
              mock(colors).roster_line('ox', data, live) { '  painted' }
            end

            it('paints it from the live row') do
              expect(lines).to eq('🎳 painted')
            end
          end

          context 'when the don has no roster row and no session' do
            let(:name) { 'beta' }
            let(:roster) { {} }

            before { mock(colors).roster_line('ox', {}, nil) { '  painted' } }

            it('paints it from its name') { expect(lines).to eq('🎳 painted') }
          end
        end

        describe '#gone?' do
          it 'is false for a core dude' do
            expect(sut.gone?(roster, 'ox', [])).to be false
          end

          it 'is false for a live fork by full name' do
            expect(sut.gone?(roster, 'ox ⑂ live', rows)).to be false
          end

          it 'is false for a fork name that is not in the roster' do
            expect(sut.gone?(roster, 'ox ⑂ missing', rows)).to be false
          end

          it 'is true for a gone fork by full name' do
            expect(sut.gone?(roster, 'ox ⑂ gone', rows)).to be true
          end

          context 'when the gone fork is off' do
            let(:parked_rows) { { 'ox ⑂ gone' => { 'id' => 'g1' } } }

            it 'is false' do
              expect(sut.gone?(roster, 'ox ⑂ gone', rows)).to be false
            end
          end
        end
      end
    end
  end
end
