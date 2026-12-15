require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'

describe Dude::Helpers::LoopsCommand do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:lister) { Object.new }
  let(:remover) { Object.new }
  let(:rows) { [['nag', 'Every 10 minutes', 'ping', '146042a8', 'sess']] }

  before do
    stub(Dude::Loops::List).new { lister }
    stub(lister).rows { rows }
    stub(Dude::Loops::Remove).new { remover }
  end

  describe '#rm' do
    it 'prints each removed row' do
      stub(remover).call([1]) { ['sent 1  nag  ping'] }

      expect { sut.rm('1') }.to output("sent 1  nag  ping\n").to_stdout
    end

    it 'prints the error and exits 1' do
      stub(remover).call([9]) { raise Dude::Loops::Remove::Error, 'loops error: no loop 9' }

      expect {
        expect { sut.rm('9') }.to raise_error(SystemExit) { |error|
          expect(error.status).to eq(1)
        }
      }.to output("loops error: no loop 9\n").to_stderr
    end
  end
end
