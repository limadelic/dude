require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/new_forks'

describe Dude::Helpers::NewForks do
  include RR::DSL

  let(:sut) { described_class.new([otter], 'kit', registry) }
  let(:otter) { dude('otter') }
  let(:registry) { Object.new }
  let(:agents) { Object.new }
  let(:refusal) { Object.new }
  let(:lark_refusal) { Object.new }
  let(:creation) { Object.new }
  let(:words) { nil }

  before do
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { [] }
    stub(Dude::Dudes::ForkRefusal)
      .new(otter, 'otter ⑂ kit', registry, []) { refusal }
    stub(refusal).call { words }
  end

  def dude(name)
    Object.new.tap { |found| stub(found).name { name } }
  end

  context 'when the dude is refused' do
    let(:words) { 'otter is a fork' }

    it 'prints the refusal and gives the dude back' do
      expect { expect(sut.call).to eq([otter]) }
        .to output("failed: otter is a fork\n").to_stderr
    end

    it 'makes no fork' do
      dont_allow(Dude::Dudes::ForkCreation).new(otter, 'kit', registry)
      expect { sut.call }
        .to output("failed: otter is a fork\n").to_stderr
    end
  end

  context 'when the dude can be forked' do
    before do
      mock(Dude::Dudes::ForkCreation).new(otter, 'kit', registry) { creation }
    end

    it 'makes the fork and gives no dude back' do
      mock(creation).call { true }
      expect(sut.call).to eq([])
    end

    it 'gives the dude back when the fork fails' do
      mock(creation).call { false }
      expect(sut.call).to eq([otter])
    end
  end

  context 'when one dude of the set is refused and the other is not' do
    let(:lark) { dude('lark') }
    let(:sut) { described_class.new([otter, lark], 'kit', registry) }
    let(:words) { 'otter is a fork' }

    before do
      stub(Dude::Dudes::ForkRefusal)
        .new(lark, 'lark ⑂ kit', registry, []) { lark_refusal }
      stub(lark_refusal).call { nil }
      mock(Dude::Dudes::ForkCreation).new(lark, 'kit', registry) { creation }
    end

    it 'makes the fork of the dude that is not refused' do
      mock(creation).call { true }
      expect { sut.call }.to output("failed: otter is a fork\n").to_stderr
    end

    it 'gives back the refused dude only' do
      mock(creation).call { true }
      expect { expect(sut.call).to eq([otter]) }
        .to output("failed: otter is a fork\n").to_stderr
    end
  end
end
