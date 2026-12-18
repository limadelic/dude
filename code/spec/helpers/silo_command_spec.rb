require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'

describe Dude::Helpers::SiloCommand do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:report) { Object.new }
  let(:name) { 'rec ⑂ agg' }

  before do
    stub(Dude::Silo::Report).new('nag') { report }
    stub(Dude::Silo::Report).new(name) { report }
    stub(report).call { ['ok state: working pid 4242'] }
    stub(report).ok? { true }
  end

  describe '#run' do
    it 'prints each check of the silo' do
      expect { sut.run(%w[nag]) }.to output(
        "ok state: working pid 4242\n"
      ).to_stdout
    end

    it 'runs the same check for check NAME' do
      expect { sut.run(%w[check nag]) }.to output(
        "ok state: working pid 4242\n"
      ).to_stdout
    end

    it 'keeps spaces and ⑂ in the name' do
      expect { sut.run([name]) }.to output(
        "ok state: working pid 4242\n"
      ).to_stdout
    end

    it 'joins unquoted words into the name' do
      expect { sut.run(%w[rec ⑂ agg]) }.to output(
        "ok state: working pid 4242\n"
      ).to_stdout
    end

    it 'does not exit when every check is ok' do
      expect { sut.run(%w[nag]) }.not_to raise_error
    end

    it 'exits with code 1 when a check is bad' do
      stub(report).ok? { false }

      expect { sut.run(%w[nag]) }.to(
        raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      )
    end

    it 'prints usage and exits 1 when no name is given' do
      expect { sut.run([]) }.to(
        raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      )
    end

    it 'prints usage when only check is given' do
      expect { sut.run(%w[check]) }.to raise_error(SystemExit)
    end

    it 'warns the usage when no name is given' do
      expect do
        begin
          sut.run([])
        rescue SystemExit
          nil
        end
      end.to output("Usage: dude silo NAME\n").to_stderr
    end
  end
end
