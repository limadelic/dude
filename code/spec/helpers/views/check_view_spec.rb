require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/views/check_view'

describe Dude::Helpers::Views::CheckView do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ fig.finch] }
  let(:registry) { Object.new }
  let(:roster) { { 'fig.finch' => { 'dom' => 'fig', 'type' => 'solo' } } }
  let(:report) { Object.new }

  before do
    stub(registry).roster { roster }
    stub(Dude::Dudes::Checks::Report).new('fig.finch', roster) { report }
    stub(report).call { ['ok state: idle pid 4242'] }
    stub(report).ok? { true }
  end

  describe '#call' do
    it 'prints the check of the dude' do
      expect { sut.call }.to output("ok state: idle pid 4242\n").to_stdout
    end

    context 'when a check of the dude is not ok' do
      before do
        stub(report).call { ['bad state: no session named fig.finch'] }
        stub(report).ok? { false }
      end

      it 'exits 1' do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end
    end
  end
end
