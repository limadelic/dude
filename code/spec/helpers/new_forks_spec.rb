require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/new_forks'

describe Dude::Helpers::NewForks do
  include RR::DSL

  let(:sut) { described_class.new([otter], 'kit', registry) }
  let(:otter) { dude('otter', 'o1') }
  let(:registry) { Object.new }
  let(:agents) { Object.new }
  let(:parentage) { Object.new }
  let(:taken) { Object.new }
  let(:transcript) { Object.new }
  let(:creation) { Object.new }

  before do
    stub(registry).roster { {} }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { [] }
    stub(Dude::Dudes::Parentage).new(anything) { parentage }
    stub(parentage).fork?(anything) { false }
    stub(Dude::Dudes::NameTaken).new(anything, registry, []) { taken }
    stub(taken).call { false }
    stub(Dude::Dudes::TranscriptFile).new(anything) { transcript }
    stub(transcript).exist? { true }
    stub(Dude::Dudes::ForkCreation).new(anything, 'kit', registry) { creation }
    stub(creation).call { true }
  end

  def dude(name, id)
    Object.new.tap do |found|
      stub(found).name { name }
      stub(found).id { id }
    end
  end

  context 'when the dude has no id' do
    let(:otter) { dude('otter', nil) }

    it 'refuses the dude with no session' do
      expect { expect(sut.call).to eq([otter]) }
        .to output("failed: no session: otter\n").to_stderr
    end

    it 'makes no fork' do
      dont_allow(Dude::Dudes::ForkCreation).new(otter, 'kit', registry)
      expect { sut.call }.to output("failed: no session: otter\n").to_stderr
    end
  end

  context 'when the transcript of the dude is not there' do
    before { stub(transcript).exist? { false } }

    it 'refuses the dude with no session' do
      expect { expect(sut.call).to eq([otter]) }
        .to output("failed: no session: otter\n").to_stderr
    end
  end

  context 'when the dude is a fork' do
    before { stub(parentage).fork?('otter') { true } }

    it 'refuses the fork' do
      expect { expect(sut.call).to eq([otter]) }
        .to output("failed: otter is a fork\n").to_stderr
    end

    it 'makes no fork' do
      dont_allow(Dude::Dudes::ForkCreation).new(otter, 'kit', registry)
      expect { sut.call }
        .to output("failed: otter is a fork\n").to_stderr
    end
  end

  context 'when the fork name is taken' do
    before { stub(taken).call { true } }

    it 'refuses the dude with the name taken' do
      expect { expect(sut.call).to eq([otter]) }
        .to output("failed: otter ⑂ kit is there already\n").to_stderr
    end

    it 'makes no fork' do
      dont_allow(Dude::Dudes::ForkCreation).new(otter, 'kit', registry)
      expect { sut.call }
        .to output("failed: otter ⑂ kit is there already\n").to_stderr
    end
  end

  context 'when one dude of the set has a taken fork' do
    let(:lark) { dude('lark', 'l1') }
    let(:sut) { described_class.new([otter, lark], 'kit', registry) }
    let(:taken_otter) { Object.new }

    before do
      stub(Dude::Dudes::NameTaken).new('otter ⑂ kit', registry, []) do
        taken_otter
      end
      stub(taken_otter).call { true }
    end

    it 'refuses only the dude with the taken fork' do
      expect { expect(sut.call).to eq([otter]) }
        .to output("failed: otter ⑂ kit is there already\n").to_stderr
    end

    it 'makes the fork of the other dude only' do
      dont_allow(Dude::Dudes::ForkCreation).new(otter, 'kit', registry)
      mock(Dude::Dudes::ForkCreation).new(lark, 'kit', registry) { creation }
      mock(creation).call { true }
      sut.call
    end
  end

  context 'when one dude of the set has no session' do
    let(:lark) { dude('lark', nil) }
    let(:sut) { described_class.new([otter, lark], 'kit', registry) }

    it 'refuses only the dude with no session' do
      expect { expect(sut.call).to eq([lark]) }
        .to output("failed: no session: lark\n").to_stderr
    end

    it 'makes the fork of the dude with a session' do
      mock(creation).call { true }
      expect { sut.call }.to output("failed: no session: lark\n").to_stderr
    end
  end

  context 'when one fork fails' do
    let(:lark) { dude('lark', 'l1') }
    let(:sut) { described_class.new([otter, lark], 'kit', registry) }
    let(:failing) { Object.new }

    before do
      stub(Dude::Dudes::ForkCreation).new(otter, 'kit', registry) { failing }
      stub(failing).call { false }
    end

    it 'goes on to the next dude and returns the failed one' do
      mock(creation).call { true }
      expect(sut.call).to eq([otter])
    end
  end
end
