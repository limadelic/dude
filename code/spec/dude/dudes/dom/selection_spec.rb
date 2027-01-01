require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/dom/selection'
require_relative '../../../../lib/dude/interface/filters'

module Dude
  module Dudes
    module Dom
      describe Selection do
        def self.filter_of(kind, name = nil, minus = false)
          Interface::Filters::Filter.new(kind, name, minus)
        end

        let(:sut) { described_class.new(terms) }

        [
          [
            'doms',
            [filter_of('doms')],
            'fig',
            true
          ],
          [
            'doms forks',
            [filter_of('doms'), filter_of('forks')],
            'fig ⑂ dew',
            true
          ],
          [
            'doms forks',
            [filter_of('doms'), filter_of('forks')],
            'fig',
            false
          ],
          [
            'doms -forks',
            [filter_of('doms'), filter_of('forks', nil, true)],
            'oak',
            true
          ],
          [
            'doms -forks',
            [filter_of('doms'), filter_of('forks', nil, true)],
            'oak ⑂ feat',
            false
          ],
          [
            'doms fork feat',
            [filter_of('doms'), filter_of('fork', 'feat')],
            'fig ⑂ feat',
            true
          ],
          [
            'doms fork feat',
            [filter_of('doms'), filter_of('fork', 'feat')],
            'oak ⑂ feat',
            true
          ],
          [
            'doms fork feat',
            [filter_of('doms'), filter_of('fork', 'feat')],
            'fig ⑂ dew',
            false
          ],
          [
            'doms fork feat',
            [filter_of('doms'), filter_of('fork', 'feat')],
            'oak',
            false
          ],
          [
            'doms fork fig ⑂ dew',
            [filter_of('doms'), filter_of('fork', 'fig ⑂ dew')],
            'fig ⑂ dew',
            true
          ],
          [
            'doms -fork feat',
            [filter_of('doms'), filter_of('fork', 'feat', true)],
            'oak',
            true
          ],
          [
            'doms -fork feat',
            [filter_of('doms'), filter_of('fork', 'feat', true)],
            'oak ⑂ feat',
            false
          ],
          [
            'doms dom fig',
            [filter_of('doms'), filter_of('dom', 'fig')],
            'fig',
            true
          ],
          [
            'doms dom fig',
            [filter_of('doms'), filter_of('dom', 'fig')],
            'fig ⑂ dew',
            false
          ],
          [
            'doms -dom fig',
            [filter_of('doms'), filter_of('dom', 'fig', true)],
            'oak',
            true
          ],
          [
            'doms fig*',
            [filter_of('doms'), filter_of('fig*')],
            'fig ⑂ dew',
            true
          ],
          [
            'doms fig*',
            [filter_of('doms'), filter_of('fig*')],
            'oak',
            false
          ],
          [
            'doms -fig*',
            [filter_of('doms'), filter_of('fig*', nil, true)],
            'oak',
            true
          ],
          [
            'doms -fig*',
            [filter_of('doms'), filter_of('fig*', nil, true)],
            'fig',
            false
          ],
          [
            'doms forks fe*',
            [filter_of('doms'), filter_of('forks'), filter_of('fe*')],
            'fig ⑂ feat',
            true
          ],
          [
            'doms forks fe*',
            [filter_of('doms'), filter_of('forks'), filter_of('fe*')],
            'fig ⑂ dew',
            false
          ],
          [
            'doms fe*',
            [filter_of('doms'), filter_of('fe*')],
            'fig ⑂ feat',
            false
          ],
          [
            'doms fe* forks',
            [filter_of('doms'), filter_of('fe*'), filter_of('forks')],
            'fig ⑂ feat',
            true
          ],
          [
            'doms -forks fe*',
            [
              filter_of('doms'),
              filter_of('forks', nil, true),
              filter_of('fe*')
            ],
            'fe',
            true
          ],
          [
            'doms fork fe*',
            [filter_of('doms'), filter_of('fork', 'fe*')],
            'fig ⑂ feat',
            true
          ],
          [
            'forks doms fork feat',
            [
              filter_of('forks'),
              filter_of('doms'),
              filter_of('fork', 'feat')
            ],
            'fig ⑂ feat',
            true
          ],
          [
            'forks doms fork feat',
            [
              filter_of('forks'),
              filter_of('doms'),
              filter_of('fork', 'feat')
            ],
            'fig ⑂ dew',
            false
          ],
          [
            'doms forks fig*',
            [filter_of('doms'), filter_of('forks'), filter_of('fig*')],
            'fig ⑂ feat',
            true
          ],
          [
            'doms forks -fe*',
            [
              filter_of('doms'),
              filter_of('forks'),
              filter_of('fe*', nil, true)
            ],
            'fig ⑂ feat',
            false
          ],
          [
            'doms forks -fe*',
            [
              filter_of('doms'),
              filter_of('forks'),
              filter_of('fe*', nil, true)
            ],
            'fig ⑂ dew',
            true
          ],
          [
            'doms fork feat fe*',
            [
              filter_of('doms'),
              filter_of('fork', 'feat'),
              filter_of('fe*')
            ],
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
    end
  end
end
