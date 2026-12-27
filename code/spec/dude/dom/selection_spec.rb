require_relative '../../spec_helper'
require_relative '../../../lib/dude/grammar/sentence'
require_relative '../../../lib/dude/dom/selection'

describe Dude::Dom::Selection do
  let(:sut) do
    described_class.new(Dude::Grammar::Sentence.new(sentence.split).terms)
  end

  [
    ['doms', 'fig', true],
    ['doms forks', 'fig ⑂ dew', true],
    ['doms forks', 'fig', false],
    ['doms -forks', 'oak', true],
    ['doms -forks', 'oak ⑂ feat', false],
    ['doms fork feat', 'fig ⑂ feat', true],
    ['doms fork feat', 'oak ⑂ feat', true],
    ['doms fork feat', 'fig ⑂ dew', false],
    ['doms fork feat', 'oak', false],
    ['doms fork fig ⑂ dew', 'fig ⑂ dew', true],
    ['doms -fork feat', 'oak', true],
    ['doms -fork feat', 'oak ⑂ feat', false],
    ['doms dom fig', 'fig', true],
    ['doms dom fig', 'fig ⑂ dew', false],
    ['doms -dom fig', 'oak', true],
    ['doms fig*', 'fig ⑂ dew', true],
    ['doms fig*', 'oak', false],
    ['doms -fig*', 'oak', true],
    ['doms -fig*', 'fig', false],
    ['doms forks fe*', 'fig ⑂ feat', true],
    ['doms forks fe*', 'fig ⑂ dew', false],
    ['doms fe*', 'fig ⑂ feat', false],
    ['doms fe* forks', 'fig ⑂ feat', true],
    ['doms -forks fe*', 'fe', true],
    ['doms fork fe*', 'fig ⑂ feat', true],
    ['forks doms fork feat', 'fig ⑂ feat', true],
    ['forks doms fork feat', 'fig ⑂ dew', false],
    ['doms forks fig*', 'fig ⑂ feat', true],
    ['doms forks -fe*', 'fig ⑂ feat', false],
    ['doms forks -fe*', 'fig ⑂ dew', true],
    ['doms fork feat fe*', 'fig ⑂ feat', true]
  ].each do |text, name, expected|
    context "when the sentence is #{text} and the dom is #{name}" do
      let(:sentence) { text }

      it 'tells whether the dom is kept' do
        expect(sut.keep?(name)).to eq(expected)
      end
    end
  end
end
