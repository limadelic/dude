require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'

describe Dude::Helpers::SiloCommand do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:report) { Object.new }

  before do
    stub(Dude::Silo::Report).new('nag', Dude::Helpers.registry.roster) { report }
    stub(report).call { ['ok state: working pid 4242'] }
    stub(report).ok? { true }
  end

  describe '#check' do
    it 'prints each check of the silo' do
      expect { sut.check('nag') }.to output(
        "ok state: working pid 4242\n"
      ).to_stdout
    end

    it 'does not exit when every check is ok' do
      expect { sut.check('nag') }.not_to raise_error
    end

    it 'exits with code 1 when a check is bad' do
      stub(report).ok? { false }

      expect { sut.check('nag') }.to(
        raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      )
    end
  end
end
