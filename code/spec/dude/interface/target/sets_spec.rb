require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/target/sets'

module Dude
  module Interface
    module Target
      describe Sets do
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
        end
      end
    end
  end
end
