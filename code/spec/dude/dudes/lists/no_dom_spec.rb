require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/no_dom'

module Dude
  module Dudes
    module Lists
      class NoDom
        describe NoDom do
          let(:pairs) { [['wren', 'w'], ['finch', 'f'], ['oak', 'o']] }
          let(:sorted) { [['finch', 'f'], ['oak', 'o'], ['wren', 'w']] }
          let(:doms) { [{ 'name' => 'plum' }] }

          describe '#head with no doms' do
            it 'gives the pairs in one list by name' do
              expect(described_class.new([]).head(pairs)).to eq([[nil, sorted]])
            end

            it 'gives nothing when there are no pairs' do
              expect(described_class.new([]).head([])).to eq([])
            end
          end

          describe '#head with doms' do
            it 'gives nothing, the no dom list goes at the end' do
              expect(described_class.new(doms).head(pairs)).to eq([])
            end
          end

          describe '#tail' do
            let(:listed) { [[HEADING, sorted]] }

            it 'gives the pairs sorted by name under the no dom heading' do
              expect(described_class.new(doms).tail(pairs)).to eq(listed)
            end

            it 'gives nothing when there are no doms' do
              expect(described_class.new([]).tail(pairs)).to eq([])
            end

            it 'gives nothing when there are no pairs' do
              expect(described_class.new(doms).tail([])).to eq([])
            end
          end
        end
      end
    end
  end
end
