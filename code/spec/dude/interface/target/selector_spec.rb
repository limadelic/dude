require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/target/selector'
require_relative '../../../../lib/dude/interface/grammar/sentence'

module Dude
  module Interface
    module Target
      describe Selector do
        let(:sut) { described_class.new(terms) }
        let(:opts) { sut.options }
        let(:minus_opts) { sut.minus.map(&:options) }
        let(:minus_types) { sut.minus.map(&:type) }
        let(:minus_forks) { sut.minus.map(&:forks?) }
        let(:minus_words) { sut.minus.map(&:filters) }

        def term(kind, name = nil, minus = false)
          Filters::Filter.new(kind, name, minus)
        end

        def minus(kind, name = nil) = term(kind, name, true)

        context 'when a dom and forks are given' do
          let(:terms) { [term('dom', 'rec'), term('forks')] }

          it('keeps the dom') { expect(sut.dom).to eq('rec') }
          it('keeps the forks filter') { expect(sut.forks?).to be true }
          it('is not contradictory') { expect(sut.contradictory?).to be false }
        end

        context 'when two different doms are given' do
          let(:terms) { [term('dom', 'rec'), term('dom', 'sun')] }

          it('is contradictory') { expect(sut.contradictory?).to be true }
          it('keeps the first dom') { expect(sut.dom).to eq('rec') }
        end

        context 'when two names of one type are given' do
          let(:terms) { [term('solo', 'oak'), term('solo', 'fern')] }

          it('is contradictory') { expect(sut.contradictory?).to be true }
          it('keeps the first name') { expect(sut.named).to eq('oak') }
        end

        context 'when two different types are given' do
          let(:terms) { [term('solos'), term('idols')] }

          it('is contradictory') { expect(sut.contradictory?).to be true }
          it('keeps the first type') { expect(sut.type).to eq('solo') }
        end

        context 'when a type is followed by a word that is no plural' do
          let(:terms) { [term('solos'), term('ls')] }

          it('is not contradictory') { expect(sut.contradictory?).to be false }
        end

        context 'when forks are given with a type' do
          let(:terms) { [term('forks'), term('solos')] }

          it('keeps the type') { expect(sut.type).to eq('solo') }
          it('keeps the forks filter') { expect(sut.forks?).to be true }
        end

        context 'when a dude is given by its exact name' do
          let(:terms) { [term('@', 'nag')] }

          it('keeps the name in the options') do
            expect(opts).to eq(dudes: ['nag'])
          end
          it('is filtered by the dude name') do
            expect(sut.filtered?).to be true
          end
        end

        context 'when a glob is given alone' do
          let(:terms) { [term('*kent')] }

          it('keeps the glob in the options') do
            expect(opts).to eq(globs: ['*kent'])
          end
          it('is filtered by the glob') { expect(sut.filtered?).to be true }
        end

        context 'when a glob comes with a dom and forks' do
          let(:terms) { [term('dom', 'rec'), term('forks'), term('*kent*')] }
          let(:expected) { { dom: 'rec', fork_globs: ['*kent*'] } }

          it('keeps the glob and the dom') { expect(opts).to eq(expected) }
        end

        context 'when a glob comes before the plural' do
          let(:terms) { [term('*kent'), term('ls')] }

          it('keeps the glob in the options') do
            expect(opts).to eq(globs: ['*kent'])
          end
        end

        context 'when a glob with a star in the middle follows ls' do
          let(:terms) { [term('ls'), term('nag*'), term('forks')] }
          let(:expected) { { fork_globs: ['nag*'] } }

          it('keeps the glob as a fork glob') { expect(opts).to eq(expected) }
          it('keeps the forks filter') { expect(sut.forks?).to be true }
        end

        context 'when a glob comes before forks' do
          let(:terms) { [term('fe*'), term('forks')] }
          let(:expected) { { fork_globs: ['fe*'] } }

          it('keeps the glob as a fork glob') { expect(opts).to eq(expected) }
        end

        context 'when a fork glob is given' do
          let(:terms) { [term('forks'), term('fe*')] }

          it('is filtered by the fork glob') do
            expect(sut.filtered?).to be true
          end
        end

        context 'when a glob is taken out of forks' do
          let(:terms) { [term('forks'), minus('fe*')] }
          let(:expected) { [{ fork_globs: ['fe*'] }] }

          it('keeps the minus fork glob') { expect(minus_opts).to eq(expected) }
          it('keeps no plain glob') { expect(sut.globs).to be_empty }
        end

        context 'when a glob is taken out before forks' do
          let(:terms) { [minus('fe*'), term('forks')] }
          let(:expected) { [{ fork_globs: ['fe*'] }] }

          it('keeps the minus fork glob') { expect(minus_opts).to eq(expected) }
        end

        context 'when forks is taken out of a glob' do
          let(:terms) { [minus('forks'), term('fe*')] }
          let(:expected) { { globs: ['fe*'] } }

          it('keeps the glob as a name glob') { expect(opts).to eq(expected) }
        end

        context 'when a glob comes with ls and no forks' do
          let(:terms) { [term('ls'), term('fe*')] }
          let(:expected) { { globs: ['fe*'] } }

          it('keeps the glob for names, not forks') do
            expect(opts).to eq(expected)
          end
        end

        context 'when the filters come in another order' do
          let(:terms) { [term('@', 'nag'), term('dom', 'rec')] }
          let(:expected) { { dom: 'rec', dudes: ['nag'] } }

          it('keeps the same options in any order') do
            expect(opts).to eq(expected)
          end
        end

        context 'when an idol role follows forks' do
          let(:terms) { [term('forks'), term('idol', 'kent')] }

          it('keeps the idol type') { expect(sut.type).to eq('idol') }
          it('keeps the forks filter') { expect(sut.forks?).to be true }
          it('keeps the role as the name') { expect(opts).to eq(named: 'kent') }
        end

        context 'when the idols filter is given' do
          let(:terms) { [term('idols')] }

          it('keeps the idol type') { expect(sut.type).to eq('idol') }
        end

        context 'when a filter word is given alone' do
          let(:terms) { [term('nags')] }

          it('keeps no type') { expect(sut.type).to be_nil }
          it('is filtered by the filter word') do
            expect(sut.filtered?).to be true
          end
        end

        context 'when a don is given alone' do
          let(:terms) { [term('don', 'rec')] }

          it('is filtered by the don alone') do
            expect(sut.filtered?).to be true
          end
        end

        %w[idol solo].each do |type|
          context "when a #{type} name follows forks" do
            let(:terms) { [term('forks'), term(type, 'oak')] }
            let(:expected) { [[type, 'oak']] }

            it('keeps the name') { expect(opts).to eq(named: 'oak') }
            it('keeps the type') { expect(sut.type).to eq(type) }
            it('gives the name and its type') do
              expect(sut.checks).to eq(expected)
            end
          end
        end

        context 'when a solo name follows dom' do
          let(:terms) { [term('dom', 'moss'), term('solo', 'fern')] }
          let(:expected) { { dom: 'moss', named: 'fern' } }

          it('keeps the dom and the name') { expect(opts).to eq(expected) }
        end

        context 'when two names of different types are given' do
          let(:terms) { [term('idol', 'oak'), term('solo', 'fern')] }

          it('is contradictory') { expect(sut.contradictory?).to be true }
          it('is filtered by the names') { expect(sut.filtered?).to be true }
        end

        context 'when a fork name is followed by a fork glob' do
          let(:terms) { [term('fork', 'feat'), term('fe*')] }
          let(:expected) { { groups: ['feat'], fork_globs: ['fe*'] } }

          it('keeps the glob and the group') { expect(opts).to eq(expected) }
          it('keeps no plain glob') { expect(sut.globs).to be_empty }
        end

        context 'when a fork name follows a plural' do
          let(:terms) { [term('ls'), term('fork', 'oak ⑂ sprout')] }
          let(:expected) { { groups: ['oak ⑂ sprout'] } }
          let(:checked) { [['fork', 'oak ⑂ sprout']] }

          it('keeps the fork name as the group') do
            expect(opts).to eq(expected)
          end
          it('keeps the forks filter') { expect(sut.forks?).to be true }
          it('checks the fork name') { expect(sut.checks).to eq(checked) }
        end

        context 'when a fork name follows dom' do
          let(:terms) { [term('dom', 'oak'), term('fork', 'sprout')] }
          let(:expected) { { dom: 'oak', groups: ['sprout'] } }

          it('keeps the dom and the fork group') do
            expect(opts).to eq(expected)
          end
          it('is filtered by the fork group') do
            expect(sut.filtered?).to be true
          end
        end

        context 'when a fork name comes before dom' do
          let(:terms) { [term('fork', 'sprout'), term('dom', 'oak')] }
          let(:expected) { { dom: 'oak', groups: ['sprout'] } }

          it('keeps the dom and the fork group') do
            expect(opts).to eq(expected)
          end
        end

        context 'when a fork glob follows dom' do
          let(:terms) { [term('dom', 'oak'), term('fork', 'sp*')] }
          let(:expected) { { dom: 'oak', groups: ['sp*'] } }

          it('keeps the glob as the group') { expect(opts).to eq(expected) }
        end

        context 'when two fork names are given' do
          let(:terms) { [term('fork', 'dew'), term('fork', 'mist')] }
          let(:expected) { { groups: %w[dew mist] } }

          it('keeps both names as groups') { expect(opts).to eq(expected) }
        end

        context 'when a fork name is taken out' do
          let(:terms) { [term('ls'), minus('fork', 'dew')] }
          let(:expected) { [{ groups: ['dew'] }] }

          it('keeps the minus fork name') { expect(minus_opts).to eq(expected) }
          it('keeps no plain group') { expect(sut.groups).to be_empty }
        end

        context 'when a don follows nags' do
          let(:terms) { [term('nags'), term('don', 'rec')] }

          it('keeps the don dom') { expect(sut.dons).to eq(['rec']) }
          it('keeps the nags filter') { expect(sut.filters).to eq(['nags']) }
          it('is filtered by the don after nags') do
            expect(sut.filtered?).to be true
          end
        end

        context 'when nags follows a dom' do
          let(:terms) { [term('dom', 'rec'), term('nags')] }

          it('keeps the nags filter') { expect(sut.filters).to eq(['nags']) }
          it('keeps the dom') { expect(sut.dom).to eq('rec') }
        end

        context 'when a dom alone is given' do
          let(:terms) { [term('dom', 'rec')] }

          it('is not filtered') { expect(sut.filtered?).to be false }
        end

        context 'when both filters are given' do
          let(:terms) { [term('nags'), term('dom', 'rec'), term('loops')] }
          let(:expected) { %w[nags loops] }

          it('keeps both filters in order') do
            expect(sut.filters).to eq(expected)
          end
        end

        context 'when a minus type is given' do
          let(:terms) { [minus('idols')] }
          let(:expected) { ['idol'] }

          it('keeps the minus type') { expect(minus_types).to eq(expected) }
          it('keeps no plain type') { expect(sut.type).to be_nil }
        end

        context 'when a minus forks filter follows ls' do
          let(:terms) { [term('ls'), minus('forks')] }
          let(:expected) { [true] }

          it('keeps the minus forks') { expect(minus_forks).to eq(expected) }
          it('keeps no plain forks filter') { expect(sut.forks?).to be false }
          it('is filtered by the minus forks') do
            expect(sut.filtered?).to be true
          end
        end

        context 'when a minus name is given' do
          let(:terms) { [minus('idol', 'kent')] }
          let(:expected) { [{ named: 'kent' }] }
          let(:kinds) { ['idol'] }

          it('keeps the minus name') { expect(minus_opts).to eq(expected) }
          it('keeps the minus type') { expect(minus_types).to eq(kinds) }
        end

        context 'when a minus glob follows ls' do
          let(:terms) { [term('ls'), minus('*finch*')] }
          let(:expected) { [{ globs: ['*finch*'] }] }

          it('keeps the minus glob') { expect(minus_opts).to eq(expected) }
          it('keeps no plain glob') { expect(sut.globs).to be_empty }
        end

        context 'when a plain filter follows a minus filter' do
          let(:terms) { [term('ls'), minus('forks'), term('dom', 'rec')] }

          it('keeps the dom as a plain filter') { expect(sut.dom).to eq('rec') }
          it('keeps the minus forks') { expect(minus_forks).to eq([true]) }
        end

        context 'when a fork name is followed by a minus filter' do
          let(:terms) do
            [
              term('ls'), term('fork', 'oak'), minus('forks'),
              term('dom', 'rec')
            ]
          end

          it('keeps the fork name as the group') do
            expect(sut.groups).to eq(['oak'])
          end
          it('keeps the dom after the minus filter') do
            expect(sut.dom).to eq('rec')
          end
        end

        context 'when two minus filters are given' do
          let(:terms) { [minus('idols'), minus('forks')] }

          it('keeps both minus filters') { expect(sut.minus.size).to eq(2) }
        end

        context 'when color is a filter' do
          let(:terms) { [term('idols'), term('color')] }
          let(:expected) { ['color'] }

          it('keeps the color in the filters') do
            expect(sut.filters).to eq(expected)
          end
        end

        context 'when color is taken out of the filters' do
          let(:terms) { [term('ls'), minus('color')] }
          let(:expected) { [['color']] }

          it('keeps color as a minus word') do
            expect(minus_words).to eq(expected)
          end
        end
      end
    end
  end
end
