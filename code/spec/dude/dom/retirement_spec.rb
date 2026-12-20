require_relative '../../spec_helper'
require_relative '../../../lib/dude/dom/retirement'

describe Dude::Dom::Retirement do
  include RR::DSL

  let(:sut) { described_class.new('zulu', registry) }
  let(:registry) { Object.new }
  let(:roster) { Object.new }
  let(:doms) { { 'zulu' => { 'label' => '~/dom/zulu🦓' } } }

  before do
    stub(registry).doms { doms }
    stub(Dude::Silo::Roster).new { roster }
  end

  describe '#remove' do
    it 'marks the dom, then prints it' do
      mock(roster).remove('doms', 'zulu')
      expect { sut.remove }.to output("removed: 🦓 zulu\n").to_stdout
    end
  end

  describe '#restore' do
    context 'when the dom is marked' do
      let(:doms) do
        { 'zulu' => { 'label' => '~/dom/zulu🦓', 'removed' => true } }
      end

      it 'unmarks the dom, then prints it' do
        mock(roster).restore('doms', 'zulu')
        expect { sut.restore }.to output("back: 🦓 zulu\n").to_stdout
      end
    end

    context 'when the dom is not marked' do
      it 'prints nothing' do
        dont_allow(roster).restore
        expect { sut.restore }.not_to output.to_stdout
      end
    end
  end
end
