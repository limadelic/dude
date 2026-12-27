require_relative '../../spec_helper'
require_relative '../../../lib/dude/grammar/sentence'
require_relative '../../../lib/dude/dom/selection'

describe Dude::Dom::Selection do
  filter = lambda do |kind, name = nil, minus = false|
    Dude::Grammar::Sentence::Filter.new(kind, name, minus)
  end

  let(:sut) { described_class.new(terms) }

  [
    [
      'doms',
      [filter.call('doms')],
      'fig',
      true
    ],
    [
      'doms forks',
      [filter.call('doms'), filter.call('forks')],
      'fig ⑂ dew',
      true
    ],
    [
      'doms forks',
      [filter.call('doms'), filter.call('forks')],
      'fig',
      false
    ],
    [
      'doms -forks',
      [filter.call('doms'), filter.call('forks', nil, true)],
      'oak',
      true
    ],
    [
      'doms -forks',
      [filter.call('doms'), filter.call('forks', nil, true)],
      'oak ⑂ feat',
      false
    ],
    [
      'doms fork feat',
      [filter.call('doms'), filter.call('fork', 'feat')],
      'fig ⑂ feat',
      true
    ],
    [
      'doms fork feat',
      [filter.call('doms'), filter.call('fork', 'feat')],
      'oak ⑂ feat',
      true
    ],
    [
      'doms fork feat',
      [filter.call('doms'), filter.call('fork', 'feat')],
      'fig ⑂ dew',
      false
    ],
    [
      'doms fork feat',
      [filter.call('doms'), filter.call('fork', 'feat')],
      'oak',
      false
    ],
    [
      'doms fork fig ⑂ dew',
      [filter.call('doms'), filter.call('fork', 'fig ⑂ dew')],
      'fig ⑂ dew',
      true
    ],
    [
      'doms -fork feat',
      [filter.call('doms'), filter.call('fork', 'feat', true)],
      'oak',
      true
    ],
    [
      'doms -fork feat',
      [filter.call('doms'), filter.call('fork', 'feat', true)],
      'oak ⑂ feat',
      false
    ],
    [
      'doms dom fig',
      [filter.call('doms'), filter.call('dom', 'fig')],
      'fig',
      true
    ],
    [
      'doms dom fig',
      [filter.call('doms'), filter.call('dom', 'fig')],
      'fig ⑂ dew',
      false
    ],
    [
      'doms -dom fig',
      [filter.call('doms'), filter.call('dom', 'fig', true)],
      'oak',
      true
    ],
    [
      'doms fig*',
      [filter.call('doms'), filter.call('fig*')],
      'fig ⑂ dew',
      true
    ],
    [
      'doms fig*',
      [filter.call('doms'), filter.call('fig*')],
      'oak',
      false
    ],
    [
      'doms -fig*',
      [filter.call('doms'), filter.call('fig*', nil, true)],
      'oak',
      true
    ],
    [
      'doms -fig*',
      [filter.call('doms'), filter.call('fig*', nil, true)],
      'fig',
      false
    ],
    [
      'doms forks fe*',
      [filter.call('doms'), filter.call('forks'), filter.call('fe*')],
      'fig ⑂ feat',
      true
    ],
    [
      'doms forks fe*',
      [filter.call('doms'), filter.call('forks'), filter.call('fe*')],
      'fig ⑂ dew',
      false
    ],
    [
      'doms fe*',
      [filter.call('doms'), filter.call('fe*')],
      'fig ⑂ feat',
      false
    ],
    [
      'doms fe* forks',
      [filter.call('doms'), filter.call('fe*'), filter.call('forks')],
      'fig ⑂ feat',
      true
    ],
    [
      'doms -forks fe*',
      [
        filter.call('doms'),
        filter.call('forks', nil, true),
        filter.call('fe*')
      ],
      'fe',
      true
    ],
    [
      'doms fork fe*',
      [filter.call('doms'), filter.call('fork', 'fe*')],
      'fig ⑂ feat',
      true
    ],
    [
      'forks doms fork feat',
      [filter.call('forks'), filter.call('doms'), filter.call('fork', 'feat')],
      'fig ⑂ feat',
      true
    ],
    [
      'forks doms fork feat',
      [filter.call('forks'), filter.call('doms'), filter.call('fork', 'feat')],
      'fig ⑂ dew',
      false
    ],
    [
      'doms forks fig*',
      [filter.call('doms'), filter.call('forks'), filter.call('fig*')],
      'fig ⑂ feat',
      true
    ],
    [
      'doms forks -fe*',
      [
        filter.call('doms'),
        filter.call('forks'),
        filter.call('fe*', nil, true)
      ],
      'fig ⑂ feat',
      false
    ],
    [
      'doms forks -fe*',
      [
        filter.call('doms'),
        filter.call('forks'),
        filter.call('fe*', nil, true)
      ],
      'fig ⑂ dew',
      true
    ],
    [
      'doms fork feat fe*',
      [filter.call('doms'), filter.call('fork', 'feat'), filter.call('fe*')],
      'fig ⑂ feat',
      true
    ]
  ].each do |text, parsed, name, expected|
    context "when the sentence is #{text} and the dom is #{name}" do
      let(:terms) { parsed }

      it 'tells whether the dom is kept' do
        expect(sut.keep?(name)).to eq(expected)
      end
    end
  end
end
