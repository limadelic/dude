require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'

describe Dude::Helpers::DonCommand do
  include RR::DSL

  let(:registry) { Object.new }
  let(:store) { Object.new }
  let(:silo_list) { Object.new }
  let(:selection) { Object.new }

  before do
    stub(Dude::Helpers).registry { registry }
    stub(store).verify!
    stub(store).verify!('nobody') { abort 'unknown dom: nobody' }
    stub(Dude::Dom::Store).new { store }
  end

  it 'prints the don of a known dom' do
    stub(Dude::Silo::List).new { silo_list }
    stub(silo_list).dons('alpha') { 'sancho' }

    expect { described_class.start(%w[list alpha]) }
      .to output("sancho\n").to_stdout
  end

  it 'exits 1 with the usage when no dom is given' do
    expect do
      expect { described_class.start(%w[list]) }.to(
        raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      )
    end.to output("Usage: dude don DOM\n").to_stderr
  end

  context 'when filters follow the dom' do
    before do
      stub(Dude::Helpers::Selection).new('don', %w[don alpha nags], registry) { selection }
      mock(selection).call
    end

    it 'lists the dom with the filters' do
      described_class.start(%w[list alpha nags])
    end
  end

  it 'exits 1 for a dom that is not known' do
    expect do
      expect { described_class.start(%w[list nobody]) }.to(
        raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      )
    end.to output("unknown dom: nobody\n").to_stderr
  end
end
