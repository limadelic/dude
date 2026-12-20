require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/don_view'

describe Dude::Helpers::DonView do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[don alpha] }
  let(:registry) { Object.new }
  let(:store) { Object.new }
  let(:silo_list) { Object.new }

  before do
    stub(Dude::Dom::Store).new(registry) { store }
    stub(store).verify!('alpha')
    stub(Dude::Silo::List).new { silo_list }
    stub(silo_list).dons('alpha') { 'sancho' }
  end

  describe '#call' do
    it 'prints the don of the dom' do
      expect { sut.call }.to output("sancho\n").to_stdout
    end
  end
end
