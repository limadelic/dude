require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/entry/minion_sentence'

describe Dude::Helpers::Entry::MinionSentence do
  include RR::DSL

  let(:sut) { described_class.new(words, nil) }

  context 'when the name is dune.sage' do
    before { mock(Dude::Minion).new('dune.sage').mock!.run }

    context 'when the name comes after minion' do
      let(:words) { %w[minion dune.sage] }

      it 'runs the minion of that dude' do
        sut.call
      end
    end

    context 'when the name comes before minion' do
      let(:words) { %w[@ dune.sage minion] }

      it 'runs the minion of that dude' do
        sut.call
      end
    end
  end

  context 'when there is no name' do
    let(:words) { %w[minion] }

    before { mock(Dude::Minion).new(nil).mock!.run }

    it 'runs the minion of no dude' do
      sut.call
    end
  end
end
