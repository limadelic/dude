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
    it 'removes the numbered loops' do
      mock(remover).call([1])

      sut.rm('1')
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

  describe '#off' do
    let(:rows) {
      [
        ['nag', 'Every 10 minutes', 'ping', '146042a8', 'sess'],
        ['silo', 'Every hour', 'beat', 'c7e638ea', 'sess']
      ]
    }

    it 'removes every listed loop' do
      mock(remover).call([1, 2])

      sut.off
    end
  end

  describe '#off with no rows' do
    let(:rows) { [] }

    it 'removes nothing and exits quietly' do
      mock(remover).call([])

      expect { sut.off }.not_to output.to_stderr
    end
  end
end

describe Dude::Helpers::LoopsCommand do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:selection) { Object.new }
  let(:registry) { Object.new }

  before do
    stub(Dude::Helpers).registry { registry }
    stub(selection).call
  end

  describe '#list with filters' do
    it 'runs the loops selection with the words' do
      mock(Dude::Helpers::Selection).new('loops', %w[loops silos], registry) { selection }

      sut.list('silos')
    end
  end
end
