require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/views/dons_view'

describe Dude::Helpers::Views::DonsView do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[dons] }
  let(:registry) { Object.new }
  let(:dude_list) { Object.new }
  let(:row) { "plum\n" }
  let(:usage) { "#{Dude::Helpers::Usage::TEXT}\n" }

  before do
    stub(Dude::Dudes::Lists::List).new { dude_list }
    stub(dude_list).dons(minus: []) { 'plum' }
  end

  def run
    sut.call
  rescue SystemExit
    nil
  end

  def exit_one = having_attributes(status: 1)

  describe '#call' do
    it('prints the dons') { expect { sut.call }.to output(row).to_stdout }

    context 'when a bare minus fork is given' do
      let(:words) { %w[dons -fork] }
      let(:row) { "alpha\n" }

      before { stub(dude_list).dons(minus: [{ forks: true }]) { 'alpha' } }

      it('prints the dons without the fork rows') do
        expect { sut.call }.to output(row).to_stdout
      end
    end

    context 'when a word is no minus fork' do
      let(:words) { %w[dons -nags] }

      it('prints the usage to stderr') do
        expect { run }.to output(usage).to_stderr
      end

      it('exits 1') do
        expect { sut.call }.to raise_error(exit_one).and output.to_stderr
      end
    end
  end
end
