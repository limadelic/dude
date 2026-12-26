require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/views/dons_view'

describe Dude::Helpers::Views::DonsView do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[dons] }
  let(:registry) { Object.new }
  let(:dude_list) { Object.new }

  before do
    stub(Dude::Dudes::Lists::List).new { dude_list }
    stub(dude_list).dons(minus: []) { 'plum' }
  end

  describe '#call' do
    it 'prints the dons' do
      expect { sut.call }.to output("plum\n").to_stdout
    end

    context 'when a bare minus fork is given' do
      let(:words) { %w[dons -fork] }

      before { stub(dude_list).dons(minus: [{ forks: true }]) { 'alpha' } }

      it 'prints the dons without the fork rows' do
        expect { sut.call }.to output("alpha\n").to_stdout
      end
    end

    context 'when a word is no minus fork' do
      let(:words) { %w[dons forks] }

      it 'prints the usage and exits 1' do
        expect { sut.call }.to raise_error(SystemExit)
          .and output(/Usage: dude FILTERS/).to_stderr
      end
    end
  end
end
