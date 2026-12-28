require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/views/don_view'
require_relative '../../../../lib/dude/refusal'

module Dude
  module Helpers
    module Views
      describe DonView do
        let(:sut) { described_class.new(words, registry) }
        let(:words) { %w[don alpha] }
        let(:registry) { Object.new }
        let(:store) { Object.new }
        let(:dude_list) { Object.new }
        let(:refusal) { Refusal }
        let(:failure) { 'unknown dom: zulu' }

        before do
          stub(Dom).store(registry) { store }
          stub(store).verify!('alpha')
          stub(Dudes).list { dude_list }
          stub(dude_list).dons('alpha') { 'plum' }
        end

        def quiet
          sut.call
        rescue refusal
          nil
        end

        describe '#call' do
          context 'when the dom is known' do
            before { mock(terminal).puts('plum') }

            it('prints the don') { sut.call }
          end

          context 'when the dom is unknown' do
            let(:words) { %w[don zulu] }

            before do
              stub(store).verify!('zulu') { raise refusal, 'unknown dom: zulu' }
              dont_allow(terminal).puts
            end

            it('aborts') do
              expect { sut.call }.to raise_error(refusal, failure)
            end

            it('prints no row') { quiet }
          end
        end
      end
    end
  end
end
