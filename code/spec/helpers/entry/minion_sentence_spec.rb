require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/entry/minion_sentence'

describe Dude::Helpers::Entry::MinionSentence do
  def send_minion(words)
    minion = double('minion', run: nil)
    expect(Dude::Minion).to receive(:new).with(*expected).and_return(minion)
    expect(minion).to receive(:run)
    described_class.new(words, nil).call
  end

  context 'when the name comes after minion' do
    let(:expected) { ['dune.sage'] }

    it 'runs the minion of that dude' do
      send_minion(%w[minion dune.sage])
    end
  end

  context 'when the name comes before minion' do
    let(:expected) { ['dune.sage'] }

    it 'runs the minion of that dude' do
      send_minion(%w[@ dune.sage minion])
    end
  end

  context 'when there is no name' do
    let(:expected) { [nil] }

    it 'runs the minion of no dude' do
      send_minion(%w[minion])
    end
  end
end
