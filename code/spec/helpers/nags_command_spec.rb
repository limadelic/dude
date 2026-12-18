require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/cli'

describe Dude::Helpers::NagsCommand do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:lister) { Object.new }
  let(:remover) { Object.new }
  let(:rows) { [['sonos', '1h', 'stuck', '/fixture/a/state.json', false]] }

  before do
    stub(Dude::Nags::List).new { lister }
    stub(lister).rows { rows }
    stub(Dude::Nags::Remove).new { remover }
  end

  describe '#off' do
    let(:rows) {
      [
        ['sonos', '1h', 'stuck', '/fixture/a/state.json', false],
        ['alpha', '2d', 'waits', '/fixture/b/state.json', false]
      ]
    }

    it 'clears every listed row' do
      mock(remover).call([1, 2]) { [] }

      sut.off
    end

    it 'prints the attach line of a waiting row' do
      attach = 'nags: 1 waits on a prompt, attach to answer'
      stub(remover).call([1, 2]) { [attach] }

      expect { sut.off }.to output(
        "nags: 1 waits on a prompt, attach to answer\n"
      ).to_stdout
    end
  end

  describe '#off with no rows' do
    let(:rows) { [] }

    it 'clears nothing and prints nothing' do
      mock(remover).call([]) { [] }

      expect { sut.off }.not_to output.to_stdout
    end
  end
end

describe Dude::Helpers::NagsCommand do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:selection) { Object.new }
  let(:registry) { Object.new }

  before do
    stub(Dude::Helpers).registry { registry }
    stub(selection).call
  end

  describe '#list with filters' do
    it 'runs the nags selection with the words' do
      mock(Dude::Helpers::Selection).new('nags', %w[nags dom rec], registry) { selection }

      sut.list('dom', 'rec')
    end
  end
end
