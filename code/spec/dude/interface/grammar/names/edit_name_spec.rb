require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/grammar/names/edit_name'

module Dude
  module Interface
    module Grammar
      describe Names::EditName do
        let(:sut) { described_class.new(args, registry) }
        let(:registry) { Object.new }
        let(:roster) { { 'walter' => {} } }

        let(:known) { Object.new }

        before do
          stub(registry).roster { roster }
          stub(registry).doms { {} }
          stub(Dudes::Lists::Known).new(registry) { known }
          stub(known).dude? { false }
        end

        describe '#call' do
          context 'when a dude section is edited' do
            let(:args) { %w[walter todo rm] }

            it { expect(sut.call).to eq %w[@ walter todo rm] }
          end

          context 'when no dude is listed' do
            let(:args) { %w[walter todo rm] }
            let(:roster) { {} }

            it('names nothing') { expect(sut.call).to be_nil }
          end
        end
      end
    end
  end
end
