require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'

describe Dude::Helpers::DonCommand do
  include RR::DSL

  let(:registry) { Object.new }
  let(:store) { Dude::Dom::Store.new(registry, '/nonexistent/doms.json') }
  let(:silo_list) { Object.new }

  before do
    stub(Dude::Helpers).registry { registry }
    stub(registry).doms { {} }
    stub(store).load { [{ 'name' => 'alpha' }] }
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
