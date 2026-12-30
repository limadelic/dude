require_relative '../../../spec_helper'
require 'dude/dudes/dom/cards'

module Dude
  module Dudes
    describe Dom::Cards do
      let(:sut) { described_class.new('walter', registry) }
      let(:registry) { Object.new }
      let(:store) { Object.new }
      let(:cards) { Object.new }
      let(:text) { 'unknown dom: walter' }

      before do
        stub(Dom::Store).new(registry) { store }
        stub(store).load { [{ 'name' => 'walter', 'path' => '/w' }] }
      end

      context 'with a known dom' do
        before do
          mock(store).verify!('walter')
          mock(Dom::OpenCards).new('/w', 'walter') { cards }
          mock(cards).call { '- #171: todos, code' }
          mock(Terminal).puts('- #171: todos, code')
        end

        it('prints the cards of its folder') { sut.call }
      end

      context 'with an unknown dom' do
        before do
          stub(store).verify! { raise Refusal, 'unknown dom: walter' }
          dont_allow(Dom::OpenCards).new
        end

        it('refuses the dom') do
          expect { sut.call }.to raise_error(Refusal, text)
        end
      end
    end
  end
end
