require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/views/doms_command'

describe Dude::Helpers::Views::DomsCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[doms] }
  let(:registry) { Object.new }
  let(:store) { Object.new }
  let(:list) { Object.new }
  let(:dudes) { Object.new }
  let(:usage) { "Usage: dude FILTERS [COMMAND]\n" }
  let(:row) { "🔴 fig 3\n" }

  before do
    stub(Dude::Dom::Store).new(registry) { store }
    stub(Dude::Dudes::Lists::List).new { dudes }
    stub(Dude::Dom::List).new(store, dudes, anything) { list }
    stub(list).call { '🔴 fig 3' }
  end

  def run_sut
    sut.call
  rescue SystemExit => error
    error
  end

  shared_examples 'the usage' do
    it('prints the usage') { expect { run_sut }.to output(usage).to_stderr }
    it('exits 1') { expect(run_sut.status).to eq(1) }
  end

  context 'when doms is the only word' do
    it 'prints the doms' do
      expect { sut.call }.to output("🔴 fig 3\n").to_stdout
    end
  end

  context 'when no dom is kept' do
    let(:words) { %w[doms fork gecko] }

    before { stub(list).call { '' } }

    it 'prints nothing' do
      expect { sut.call }.to output('').to_stdout
    end
  end

  context 'when a star word is a filter' do
    let(:words) { %w[doms fig*] }

    it('prints the doms') { expect { sut.call }.to output(row).to_stdout }
  end

  context 'when a dom name is given' do
    let(:words) { %w[doms dom fig] }

    before { mock(store).verify!('fig') }

    it('checks that the dom is known') { sut.call }
    it('prints the dom') { expect { sut.call }.to output(row).to_stdout }
  end

  context 'when a fork is the filter' do
    let(:words) { %w[doms fork dew] }

    let(:names) { ['fig', 'fig ⑂ dew'] }

    before do
      stub(Dude::Dom::List).new(store, dudes, anything) do |_, _, selection|
        stub(list).call do
          names.select { |name| selection.keep?(name) }.join("\n")
        end
        list
      end
    end

    it 'prints only the dom the selection keeps' do
      expect { sut.call }.to output("fig ⑂ dew\n").to_stdout
    end
  end

  [
    %w[doms off], %w[doms rm 1], %w[doms eli], %w[doms sort], %w[doms on],
    %w[doms ls], %w[ls doms], %w[doms -doms], %w[doms nags],
    %w[doms color green], %w[doms @ fig.finch], %w[doms don fig],
    %w[doms fig], %w[doms dom]
  ].each do |sentence|
    context "when the sentence is #{sentence.join(' ')}" do
      let(:words) { sentence }

      it_behaves_like 'the usage'
    end
  end
end
