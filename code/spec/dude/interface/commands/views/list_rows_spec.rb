require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/views/list_rows'

module Dude
  module Interface
    module Commands
      module Views
        describe ListRows do
          let(:sut) { described_class.new(words, registry, sources, kind) }
          let(:words) { %w[dom bay nags] }
          let(:kind) { 'nags' }
          let(:registry) { Object.new }
          let(:nags) { Object.new }
          let(:loops) { Object.new }
          let(:sources) { { 'nags' => nags, 'loops' => loops } }
          let(:selection) { Object.new }
          let(:known) { Object.new }
          let(:nag_row) do
            ['bay.reed', '1h', 'stuck', '/fixture/a/state.json', false]
          end
          let(:other_nag) {
            ['moss.pike', '2d', 'login', '/fixture/b/state.json', false]
          }
          let(:loop_row) do
            ['bay.reed', 'Every hour', 'beat', 'c7e638ea', 'sess']
          end
          let(:every) { [nag_row, other_nag] }
          let(:blocks) { [['🌊 bay', [['bay.reed', '  bay.reed']]]] }

          before do
            stub(nags).rows { [nag_row, other_nag] }
            stub(loops).rows { [loop_row] }
            mock(Dudes::Lists::Known).new(registry) { known }
            stub(known).hidden { [] }
          end

          describe '#call' do
            context 'when nags is the only term' do
              let(:words) { %w[nags] }

              before { dont_allow(Target::Selection).new }

              it('lists every row of the source') do
                expect(sut.call).to eq(every)
              end
            end

            context 'when a dude is removed and nags is the only term' do
              let(:words) { %w[nags] }

              before do
                stub(known).hidden { ['moss.pike'] }
                dont_allow(Target::Selection).new
              end

              it('takes out the removed dude') do
                expect(sut.call).to eq([nag_row])
              end
            end

            context 'when there is more than one term' do
              before do
                mock(Target::Selection)
                  .new(words, registry, sources) do
                  selection
                end
                stub(selection).blocks { blocks }
              end

              it('lists the rows of the set') do
                expect(sut.call).to eq([nag_row])
              end

              context 'when the dude of the set is removed' do
                before { stub(known).hidden { ['bay.reed'] } }

                it('drops a removed dude of the set') do
                  expect(sut.call).to eq([])
                end
              end
            end

            context 'when loops is the kind of a set' do
              let(:kind) { 'loops' }
              let(:words) { %w[dom bay loops] }

              before do
                mock(Target::Selection)
                  .new(words, registry, sources) do
                  selection
                end
                stub(selection).blocks { blocks }
              end

              it('lists the loops of the set') do
                expect(sut.call).to eq([loop_row])
              end
            end
          end
        end
      end
    end
  end
end
