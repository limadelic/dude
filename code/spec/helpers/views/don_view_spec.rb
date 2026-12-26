require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/views/don_view'
require_relative '../../../lib/dude/dom/unknown'

describe Dude::Helpers::Views::DonView do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[don alpha] }
  let(:registry) { Object.new }
  let(:store) { Object.new }
  let(:dude_list) { Object.new }

  before do
    stub(Dude::Dom::Store).new(registry) { store }
    stub(store).verify!('alpha')
    stub(Dude::Dudes::Lists::List).new { dude_list }
    stub(dude_list).dons('alpha') { 'plum' }
  end

  describe '#call' do
    it 'prints the don of the dom' do
      expect { sut.call }.to output("plum\n").to_stdout
    end

    context 'when the dom is unknown' do
      let(:words) { %w[don zulu] }

      before do
        stub(store).verify!('zulu') { raise Dude::Dom::Unknown, 'dom error' }
      end

      it 'aborts with the unknown dom and prints no row' do
        expect { sut.call }.to raise_error(Dude::Dom::Unknown)
          .and output('').to_stdout
      end
    end
  end
end
