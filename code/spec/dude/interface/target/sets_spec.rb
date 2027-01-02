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
            let(:act) { sut.call(selector) }
            let(:sets) { [['rec.one']] }

            before do
              stub(selector).filters { [] }
              stub(selector).dons { ['rec'] }
              mock(DonName).new('rec', registry) { don_name }
              stub(don_name).call { 'rec.one' }
            end

            it('gives the don name as the set') { expect(act).to eq(sets) }
          end

          context 'when a filter and a don are given' do
            let(:filter) { 'nags' }
            let(:don_name) { Object.new }
            let(:act) { sut.call(selector) }
            let(:sets) { [['plum.wren'], ['rec.one']] }

            before do
              stub(nags).names(registry) { ['plum.wren'] }
              stub(selector).dons { ['rec'] }
              stub(DonName).new { don_name }
              stub(don_name).call { 'rec.one' }
            end

            it('gives the filter set, then the don') { expect(act).to eq(sets) }
          end
        end

        describe '#minus' do
          let(:clause) { Object.new }
          let(:kept) { { type: 'solo', forks: false, sets: [['plum.wren']] } }
          let(:act) { sut.minus(selector) }
          let(:want) { [kept.merge(dom: 'rec')] }

          before do
            stub(selector).minus { [clause] }
            stub(clause).type { 'solo' }
            stub(clause).forks? { false }
            stub(clause).options { { dom: 'rec' } }
            stub(clause).filters { ['nags'] }
            stub(clause).dons { [] }
            stub(nags).names(registry) { ['plum.wren'] }
          end

          it('gives type, forks, sets and options') { expect(act).to eq(want) }
        end
      end
    end
  end
end
