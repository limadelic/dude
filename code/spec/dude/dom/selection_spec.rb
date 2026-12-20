require_relative '../../spec_helper'
require_relative '../../../lib/dude/sentence'
require_relative '../../../lib/dude/dom/selection'

describe Dude::Dom::Selection do
  let(:sut) { described_class.new(Dude::Sentence.new(sentence.split).terms) }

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
    ['forks doms fork feat', 'fig ⑂ feat', true],
    ['forks doms fork feat', 'fig ⑂ dew', false]
  ].each do |text, name, expected|
    context "when the sentence is #{text} and the dom is #{name}" do
      let(:sentence) { text }

      it 'tells whether the dom is kept' do
        expect(sut.keep?(name)).to eq(expected)
      end
    end
  end
end
