require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/rename/plan'

module Dude
  module Dudes
    module Moves
      describe Rename::Plan do
        let(:sut) { described_class.new(names, ids, homes, agents, solos) }
        let(:names) { { 'otter' => 'wren', 'otter ⑂ dew' => 'wren ⑂ dew' } }
        let(:ids) { { 'otter' => 'o1', 'otter ⑂ dew' => 'd1' } }
        let(:homes) { { '/h/otter' => '/h/wren' } }
        let(:agents) { { 'otter' => 'wren' } }
        let(:solos) { {} }
        let(:list) do
          [
            [:session, 'o1', 'wren', homes, agents],
            [:session, 'd1', 'wren ⑂ dew', homes, agents],
            [:trash, names, homes, agents],
            [:folder],
            [:park, names, homes, agents]
          ]
        end

        let(:move) { [:roster, names, homes, solos] }
        let(:roster) { sut.roster }

        let(:moves) { sut.moves }

        it('gives the family, folder before park') { expect(moves).to eq(list) }

        it('gives the roster move apart, last') { expect(roster).to eq(move) }

        context 'with one name' do
          let(:names) { { 'otter' => 'wren' } }
          let(:list) do
            [
              [:session, 'o1', 'wren', homes, agents],
              [:trash, names, homes, agents],
              [:folder],
              [:park, names, homes, agents]
            ]
          end

          it('gives one session move') { expect(sut.moves).to eq(list) }
        end

        context 'with no homes' do
          let(:homes) { {} }
          let(:agents) { {} }
          let(:list) do
            [
              [:session, 'o1', 'wren', {}, {}],
              [:session, 'd1', 'wren ⑂ dew', {}, {}],
              [:trash, names, {}, {}],
              [:folder],
              [:park, names, {}, {}]
            ]
          end

          it('gives the same order with no homes') do
            expect(sut.moves).to eq(list)
          end
        end
      end
    end
  end
end
