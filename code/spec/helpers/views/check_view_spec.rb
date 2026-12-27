require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/views/check_view'

describe Dude::Helpers::Views::CheckView do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[@ fig.finch] }
  let(:registry) { Object.new }
  let(:roster) { { 'fig.finch' => { 'dom' => 'fig', 'type' => 'solo' } } }
  let(:report) { Object.new }
  let(:lines) do
    ['ok state: idle pid 4242', 'ok local: /fixture/CLAUDE.local.md']
  end
  let(:text) { lines.map { |line| "#{line}\n" }.join }

  before do
    stub(registry).roster { roster }
    stub(Dude::Dudes::Checks::Report).new('fig.finch', roster) { report }
    stub(report).call { lines }
    stub(report).ok? { true }
  end

  def run
    sut.call
  rescue SystemExit
    nil
  end

  def exit_one = having_attributes(status: 1)

  describe '#call' do
    it('prints the check') { expect { sut.call }.to output(text).to_stdout }

    context 'when a check of the dude is not ok' do
      let(:bad) { 'bad state: no session named fig.finch' }

      before do
        stub(report).call { [bad] }
        stub(report).ok? { false }
      end

      it('prints the bad line') do
        expect { run }.to output("#{bad}\n").to_stdout
      end

      it('exits 1') do
        expect { sut.call }.to raise_error(exit_one).and output.to_stdout
      end
    end
  end
end
