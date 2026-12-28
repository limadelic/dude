require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/dom_cards'

describe Dude::Helpers::Notes::DomCards do
  include RR::DSL

  let(:sut) { described_class.new('walter', registry) }
  let(:registry) { Object.new }
  let(:store) { Object.new }
  let(:cards) { Object.new }
  let(:text) { 'unknown dom: walter' }

  before do
    stub(Dude::Dom::Store).new(registry) { store }
    stub(store).load { [{ 'name' => 'walter', 'path' => '/w' }] }
  end

  context 'with a known dom' do
    before do
      mock(store).verify!('walter')
      mock(Dude::Dom::OpenCards).new('/w', 'walter') { cards }
      mock(cards).call { '- #171: todos, code' }
    end

    it('prints the cards of its folder') do
      expect { sut.call }.to output("- #171: todos, code\n").to_stdout
    end
  end

  context 'with an unknown dom' do
    before do
      stub(store).verify! { raise Dude::Refusal, 'unknown dom: walter' }
      dont_allow(Dude::Dom::OpenCards).new
    end

    it('refuses the dom') do
      expect { sut.call }.to raise_error(Dude::Refusal, text)
    end
  end
end
