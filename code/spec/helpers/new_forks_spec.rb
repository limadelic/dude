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
    $stderr = StringIO.new
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { [] }
    stub(Dude::Dudes::ForkRefusal)
      .new(otter, 'otter ⑂ kit', registry, []) { refusal }
    stub(refusal).call { words }
  end

  after { $stderr = STDERR }

  def dude(name)
    Object.new.tap { |found| stub(found).name { name } }
  end

  context 'when the dude is refused' do
    let(:words) { 'otter is a fork' }

    it 'prints the refusal' do
      expect { sut.call }.to output("failed: otter is a fork\n").to_stderr
    end

    it 'gives the dude back' do
      expect(sut.call).to eq([otter])
    end

    it 'makes no fork' do
      dont_allow(Dude::Dudes::ForkCreation).new(otter, 'kit', registry)
      sut.call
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

  context 'when a set has two dudes' do
    let(:lark) { dude('lark') }
    let(:sut) { described_class.new([otter, lark], 'kit', registry) }

    before do
      stub(Dude::Dudes::ForkRefusal)
        .new(lark, 'lark ⑂ kit', registry, []) { lark_refusal }
      stub(lark_refusal).call { nil }
      stub(Dude::Dudes::ForkCreation).new(lark, 'kit', registry) { creation }
    end

    context 'when one dude of the set is refused' do
      let(:words) { 'otter is a fork' }

      context 'when the other fork is made' do
        before { stub(creation).call { true } }

        it 'prints the refusal' do
          expect { sut.call }.to output("failed: otter is a fork\n").to_stderr
        end

        it 'gives back the refused one' do
          expect(sut.call).to eq([otter])
        end
      end

      it 'makes the fork of the other dude' do
        mock(creation).call { true }
        sut.call
      end
    end

    context 'when the first fork of a set fails' do
      let(:failing) { Object.new }

      before do
        stub(Dude::Dudes::ForkCreation).new(otter, 'kit', registry) { failing }
        stub(failing).call { false }
      end

      it 'goes on to the next dude and gives back the failed one' do
        mock(creation).call { true }
        expect(sut.call).to eq([otter])
      end
    end
  end
end
