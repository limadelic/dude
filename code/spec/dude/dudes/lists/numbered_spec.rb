require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/numbered'

module Dude
  module Dudes
    module Lists
      describe Numbered do
        let(:sut) { described_class.new(blocks) }
        let(:blocks) do
          [
            ['🐶 alpha', [['alpha.one', '  alpha.one'], ['fork', '  fork']]],
            ['❔ no dom', [['gamma', '  gamma']]]
          ]
        end
        let(:alpha) do
          ['🐶 alpha', [['alpha.one', '  1  alpha.one'], ['fork', '  2  fork']]]
        end
        let(:gamma) { ['❔ no dom', [['gamma', '  3  gamma']]] }
        let(:names) { sut.rows.map(&:first) }

        it('keeps the print order') { expect(sut.call.first).to eq(alpha) }
        it('numbers through all blocks') { expect(sut.call.last).to eq(gamma) }
        let(:order) { %w[alpha.one fork gamma] }

        it('lists names in order') { expect(names).to eq(order) }

        context 'when a row has a session id' do
          let(:blocks) { [['🐶 alpha', [['x', '  x', 'sid']]]] }

          it('gives the session id') { expect(sut.rows).to eq([['x', 'sid']]) }
        end
      end
    end
  end
end
