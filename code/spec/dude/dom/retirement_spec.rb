require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/retirement'

describe Dude::Dom::Retirement do
  include RR::DSL

  let(:sut) { described_class.new(name, registry) }
  let(:name) { 'zulu' }
  let(:registry) { Object.new }
  let(:roster) { Object.new }
  let(:doms) { { 'zulu' => { 'label' => '~/dom/zulu  🦓' } } }

  before do
    stub(registry).doms { doms }
    stub(Dude::Dudes::Roster).new { roster }
  end

  describe '#remove' do
    before { mock(roster).remove('doms', 'zulu') }

    it 'marks the dom, then prints it' do
      expect { sut.remove }.to output("removed: 🦓 zulu\n").to_stdout
    end
  end

  describe '#restore' do
    context 'when the dom is marked' do
      let(:doms) do
        { 'zulu' => { 'label' => '~/dom/zulu🦓', 'removed' => true } }
      end

      before { mock(roster).restore('doms', 'zulu') }

      it 'unmarks the dom, then prints it' do
        expect { sut.restore }.to output("back: 🦓 zulu\n").to_stdout
      end
    end

    context 'when the dom is not marked' do
      before { dont_allow(roster).restore }

      it 'prints nothing' do
        expect { sut.restore }.not_to output.to_stdout
      end
    end
  end

  describe 'a fork with no icon of its own' do
    let(:name) { 'fig ⑂ feat' }
    let(:doms) do
      {
        'fig' => { 'label' => '~/dom/fig  🔴' },
        'fig ⑂ feat' => { 'label' => '~/dom/fig ⑂ feat', 'removed' => true }
      }
    end

    describe '#remove' do
      before { mock(roster).remove('doms', 'fig ⑂ feat') }

      it 'prints the removed fork with no icon' do
        expect { sut.remove }.to output("removed: fig ⑂ feat\n").to_stdout
      end
    end

    describe '#restore' do
      before { mock(roster).restore('doms', 'fig ⑂ feat') }

      it 'prints the restored fork with no icon' do
        expect { sut.restore }.to output("back: fig ⑂ feat\n").to_stdout
      end
    end
  end
end
