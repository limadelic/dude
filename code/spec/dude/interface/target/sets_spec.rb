require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/target/sets'

module Dude
  module Interface
    module Target
      describe Sets do
        DonName = Dudes::Dom::DonName

        let(:sut) { described_class.new(sources, registry) }
        let(:sources) { { 'nags' => nags, 'color' => colored } }
        let(:nags) { Object.new }
        let(:registry) { Object.new }
        let(:colored) { Object.new }
        let(:selector) { Object.new }

        before do
          stub(selector).filters { [filter] }
          stub(selector).dons { [] }
        end

        describe '#call' do
          context 'when a color is a filter' do
            let(:filter) { 'color' }

            before { stub(colored).names(registry) { ['fig.finch'] } }

            it 'gives the colored dudes as the set' do
              expect(sut.call(selector)).to eq([['fig.finch']])
            end
          end

          context 'when a list is a filter' do
            let(:filter) { 'nags' }

            before { stub(nags).names(registry) { ['plum.wren'] } }

            it 'gives the names of the list as the set' do
              expect(sut.call(selector)).to eq([['plum.wren']])
            end
          end

          context 'when a don is given' do
            let(:don_name) { Object.new }

            before do
              stub(selector).filters { [] }
              stub(selector).dons { ['rec'] }
              mock(DonName).new('rec', registry) { don_name }
              stub(don_name).call { 'rec.one' }
            end

            it 'gives the name of the don as the set' do
              expect(sut.call(selector)).to eq([['rec.one']])
            end
          end

          context 'when a filter and a don are given' do
            let(:filter) { 'nags' }
            let(:don_name) { Object.new }

            before do
              stub(nags).names(registry) { ['plum.wren'] }
              stub(selector).dons { ['rec'] }
              stub(DonName).new { don_name }
              stub(don_name).call { 'rec.one' }
            end

            it 'gives the filter set first, then the don set' do
              expect(sut.call(selector)).to eq([['plum.wren'], ['rec.one']])
            end
          end
        end

        describe '#minus' do
          let(:clause) { Object.new }
          let(:kept) { { type: 'solo', forks: false, sets: [['plum.wren']] } }

          before do
            stub(selector).minus { [clause] }
            stub(clause).type { 'solo' }
            stub(clause).forks? { false }
            stub(clause).options { { dom: 'rec' } }
            stub(clause).filters { ['nags'] }
            stub(clause).dons { [] }
            stub(nags).names(registry) { ['plum.wren'] }
          end

          it 'gives the type, forks, sets and options of the clause' do
            expect(sut.minus(selector)).to eq([kept.merge(dom: 'rec')])
          end
        end
      end
    end
  end
end
