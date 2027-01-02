require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/trash/dom'

module Dude
  module Dudes
    module Moves
      describe Trash::Dom do
        let(:sut) { described_class.new('elm', registry, rows: rows) }
        let(:registry) { Object.new }
        let(:rows) { Object.new }
        let(:back) { Object.new }

        describe '#call' do
          context 'when trashed dudes are of the dom' do
            before do
              stub(rows).dom_names('elm') { %w[elm elm.fern] }
              mock(Trash::Back).new('elm', registry) { back }
              mock(Trash::Back).new('elm.fern', registry) { back }
              stub(back).call { true }
            end

            it('brings each trashed dude of the dom back') { sut.call }

            it('gives the names brought back') do
              expect(sut.call).to eq %w[elm elm.fern]
            end
          end

          context 'when a trashed dude of the dom has no session' do
            let(:refused) { Object.new }

            before do
              stub(rows).dom_names('elm') { %w[elm elm.fern] }
              stub(Trash::Back).new('elm', registry) { back }
              stub(Trash::Back).new('elm.fern', registry) { refused }
              stub(back).call { true }
              stub(refused).call { false }
            end

            let(:names) { sut.call }

            it('names only those brought back') { expect(names).to eq %w[elm] }
          end

          context 'when no trashed dude is of the dom' do
            before do
              stub(rows).dom_names('elm') { [] }
              dont_allow(Trash::Back).new
            end

            it('brings nothing back') { sut.call }
          end
        end
      end
    end
  end
end
