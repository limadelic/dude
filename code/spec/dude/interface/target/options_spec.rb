require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/target/options'

module Dude
  module Interface
    module Target
      describe Options do
        let(:selector) { Object.new }
        let(:sets) { Object.new }
        let(:sut) { described_class.new(selector, sets) }

        before do
          stub(selector).options { { type: 'all' } }
          stub(selector).minus { [] }
          stub(selector).filters { [] }
          stub(selector).dons { [] }
        end

        it('gives the options') { expect(sut.call).to eq(type: 'all') }

        context 'when the selector has a filter' do
          before do
            stub(selector).filters { ['f'] }
            stub(sets).call(selector) { 's' }
          end

          it('adds sets') { expect(sut.call).to eq(type: 'all', sets: 's') }
        end

        context 'when the selector has minus' do
          before do
            stub(selector).minus { ['x'] }
            stub(sets).minus(selector) { 'm' }
          end

          it('adds minus') { expect(sut.call).to eq(type: 'all', minus: 'm') }
        end
      end
    end
  end
end
