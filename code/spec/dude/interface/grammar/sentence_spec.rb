require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/grammar/sentence'
require_relative '../../../../lib/dude/refusal'

module Dude
  module Interface
    module Grammar
      describe Sentence do
        ALONE = 'all stands alone, try: dude all COMMAND'
        RM = '-rm takes one dude at a time: name one'
        Filter = Filters::Filter
        let(:sut) { described_class.new(sentence.split) }
        let(:reading) { [sut.filters, sut.command, sut.words] }

        [
          ['ls', ['ls'], 'list', []],
          ['dom fig forks', ['dom fig', 'forks'], 'list', []],
          ['forks dom fig', ['forks', 'dom fig'], 'list', []],
          ['ls -color', ['ls', '-color'], 'list', []],
          ['ls color forks', ['ls', 'color', 'forks'], 'list', []],
          ['ls color', ['ls', 'color'], 'list', []],
          ['color', [], 'color', []],
          ['color red', [], 'color', %w[red]],
          ['color forks', ['color', 'forks'], 'list', []],
          ['color @ lark', ['color', '@ lark'], 'list', []],
          ['color off', ['color'], 'off', []],
          ['color on', ['color'], 'on', []],
          ['dom fig on', ['dom fig'], 'on', []],
          ['on dom fig', ['dom fig'], 'on', []],
          ['dom fig -forks off', ['dom fig', '-forks'], 'off', []],
          ['@ otter rm', ['@ otter'], 'rm', []],
          ['@ otter -rm', ['@ otter'], '-rm', []],
          ['dom fig forks rm', ['dom fig', 'forks'], 'rm', []],
          ['loops rm 1 3 4', ['loops'], 'rm', %w[1 3 4]],
          ['loops rm walter', ['loops'], 'rm', %w[walter]],
          ['nags off', ['nags'], 'off', []],
          ['dom fig nags forks off', ['dom fig', 'nags', 'forks'], 'off', []],
          ['dom fig sort', ['dom fig'], 'sort', []],
          ['idols *kent* color green', ['idols', '*kent*'], 'color', %w[green]],
          ['ls -color color green', ['ls', '-color'], 'color', %w[green]],
          ['@ wren mv plum', ['@ wren'], 'mv', %w[plum]],
          ['dom fig eli', ['dom fig'], 'eli', []],
          ['new solo robin dom fig', ['dom fig'], 'new', %w[solo robin]],
          ['dom fig new solo robin', ['dom fig'], 'new', %w[solo robin]],
          ['new fork feat @ otter', ['@ otter'], 'new', %w[fork feat]],
          ['@ otter new fork feat', ['@ otter'], 'new', %w[fork feat]],
          [
            'new solo robin dom fig color orange', ['dom fig'], 'new',
            %w[solo robin color orange]
          ],
          [
            'new solo robin color orange dom fig', ['dom fig'], 'new',
            %w[solo robin color orange]
          ],
          [
            'dom fig new solo robin color orange', ['dom fig'], 'new',
            %w[solo robin color orange]
          ],
          [
            'new solo robin ⑂ feat dom fig color orange', ['dom fig'], 'new',
            %w[solo robin ⑂ feat color orange]
          ],
          [
            'dom fig new solo robin please', ['dom fig'], 'message',
            %w[new solo robin please]
          ],
          ['new solo robin please', [], 'usage', []],
          ['dom fig new solo robin color gren', [], 'usage', []],
          ['dom fig new solo robin color', [], 'usage', []],
          ['dom fig new solo robin color orange please', [], 'usage', []],
          ['new solo robin color gren dom fig', [], 'usage', []],
          ['new solo robin dom fig color gren', [], 'usage', []],
          ['mv robin dom fig color orange', [], 'usage', []],
          ['new dom fig robin color orange', [], 'usage', []],
          ['dom fig color gren', [], 'usage', []],
          ['dom fig timeout five', [], 'usage', []],
          ['dom fig timeout 0', [], 'usage', []],
          [
            'dom fig timeout five 5', ['dom fig'], 'message',
            %w[timeout five 5]
          ],
          ['new dom zulu 🦓', [], 'new', ['dom', 'zulu', '🦓']],
          ['new dom fig ⑂ feat', [], 'new', ['dom', 'fig', '⑂', 'feat']],
          ['nags on it', ['nags'], 'message', %w[on it]],
          [
            'nags I just logged in again, continue', ['nags'], 'message',
            ['I', 'just', 'logged', 'in', 'again,', 'continue']
          ],
          ['dom fig off please', ['dom fig'], 'message', %w[off please]],
          [
            'dom fig robin new solo', ['dom fig'], 'message',
            %w[robin new solo]
          ],
          ['fork wren ⑂ feat off', ['fork wren ⑂ feat'], 'off', []],
          ['off fork wren ⑂ feat', ['fork wren ⑂ feat'], 'off', []],
          [
            '@ wren ⑂ feat hi there', ['@ wren ⑂ feat'], 'message', %w[hi there]
          ],
          ['ls -fork wren ⑂ feat', ['ls', '-fork wren ⑂ feat'], 'list', []],
          ['ls -fork', ['ls', '-forks'], 'list', []],
          ['dons -fork', ['dons', '-forks'], 'list', []],
          ['dons -bogus', [], 'usage', []],
          ['@ wren ⑂ feat mv plum', ['@ wren ⑂ feat'], 'mv', %w[plum]],
          ['mv wren ⑂ feat', [], 'mv', %w[wren ⑂ feat]],
          ['@ wren mv dom fig', ['@ wren'], 'mv', %w[dom fig]],
          ['mv dom fig @ wren', ['@ wren'], 'mv', %w[dom fig]],
          ['@ wren mv dom fig ⑂ feat', ['@ wren'], 'mv', %w[dom fig ⑂ feat]],
          [
            'forks d* mv dom fig fork feat', ['forks', 'd*'], 'mv',
            %w[dom fig fork feat]
          ],
          ['mv dom fig fork feat', [], 'mv', %w[dom fig fork feat]],
          [
            '@ otter mv dom fig please', ['@ otter'], 'message',
            %w[mv dom fig please]
          ],
          [
            'dom fig new fork wren ⑂ feat', ['dom fig'], 'new',
            %w[fork wren ⑂ feat]
          ],
          ['dom', [], 'message', ['dom']],
          ['move', [], 'message', ['move']],
          ['@ otter move fig', ['@ otter'], 'message', %w[move fig]],
          ['ls don fig', ['ls', 'don fig'], 'list', []],
          ['dom on', ['dom on'], 'list', []],
          ['all off', ['all'], 'off', []],
          ['doms', ['doms'], 'list', []],
          ['forks doms', ['forks', 'doms'], 'list', []],
          ['doms fork feat', ['doms', 'fork feat'], 'list', []],
          ['doms -fig* dom fig', ['doms', '-fig*', 'dom fig'], 'list', []],
          ['doms dom fig off', ['doms', 'dom fig'], 'off', []],
          ['doms fig', ['doms'], 'message', ['fig']],
          ['cat', [], 'cat', []],
          ['cat todo', [], 'cat', ['todo']],
          ['@ heron cat', ['@ heron'], 'message', %w[cat]],
          ['@ heron cat todo', ['@ heron'], 'message', %w[cat todo]],
          ['nags cat', ['nags'], 'message', %w[cat]],
          ['fork fe*', ['fork fe*'], 'list', []],
          ['ls -fe*', ['ls', '-fe*'], 'list', []],
          ['don rec', ['don rec'], 'list', []],
          ['dom off', ['dom off'], 'list', []],
          ['dom wake', ['dom wake'], 'list', []],
          ['dom sort', ['dom sort'], 'list', []]
        ].each do |text, filters, command, words|
          context "when the sentence is #{text}" do
            let(:sentence) { text }

            it 'reads the filters, command and words' do
              expect(reading).to eq([filters, command, words])
            end
          end
        end

        context 'when the full name is one quoted word' do
          let(:sut) { described_class.new(['@', 'wren ⑂ feat', 'off']) }

          it 'reads the filter and the command' do
            expect(reading).to eq([['@ wren ⑂ feat'], 'off', []])
          end
        end

        context 'when a command comes first and a word is left over' do
          let(:sentence) { 'on it' }

          it 'is the usage' do
            expect(sut.command).to eq('usage')
          end
        end

        context 'when a color is not one of the colors' do
          let(:sentence) { '@ otter color mauve' }

          it 'is the usage' do
            expect(sut.command).to eq('usage')
          end
        end

        [
          ['new solo x color red', 'new'],
          ['new solo x color default', 'new'],
          ['new solo x color reddish', 'usage'],
          ['new solo x color xred', 'usage'],
          ['new solo x color ⑂ red', 'usage']
        ].each do |text, command|
          context "when the sentence is #{text}" do
            let(:sentence) { text }

            it "is the #{command}" do
              expect(sut.command).to eq(command)
            end
          end
        end

        context 'when a color is the last filter and the words are no color' do
          let(:sentence) { 'ls color gren' }

          it 'has no filters and is the usage' do
            expect(reading).to eq([[], 'usage', []])
          end
        end

        context 'when a minus color is followed by words' do
          let(:sentence) { 'ls -color hi' }

          it 'is a message to the dudes' do
            expect(reading).to eq([['ls', '-color'], 'message', ['hi']])
          end
        end

        context 'when a minus word that is no filter follows a filter' do
          let(:sentence) { 'idols -gecko' }

          it 'is the usage' do
            expect(reading).to eq([[], 'usage', []])
          end
        end

        context 'when a minus word that is no filter is in a message' do
          let(:sentence) { 'dom elm please -x now' }

          it 'is a message to the dom' do
            expect(reading).to eq([['dom elm'], 'message', %w[please -x now]])
          end
        end

        context 'when mv has no word' do
          let(:sentence) { '@ wren mv' }

          it 'is the mv command' do
            expect(sut.command).to eq('mv')
          end
        end

        context 'when new solo has no name' do
          let(:sentence) { 'dom fig new solo' }

          it 'is a message' do
            expect(sut.command).to eq('message')
          end
        end

        describe 'all as a filter' do
          [
            'dom fig all off', '-all off'
          ].each do |text|
            context "when the sentence is #{text}" do
              let(:sentence) { text }

              it('refuses') { expect { sut }.to raise_error(Refusal, ALONE) }
            end
          end

          context 'when a known dude is named before all' do
            let(:sut) { described_class.new(%w[@ otter all is green]) }

            it('refuses') { expect { sut }.to raise_error(Refusal, ALONE) }
          end

          describe 'a quoted pattern as the first word is a filter' do
            {
              ['* ⑂ pear', 'off'] => [['* ⑂ pear'], 'off', []],
              ['* ⑂ pear'] => [['* ⑂ pear'], 'list', []],
              ['off', '* ⑂ pear'] => [['* ⑂ pear'], 'off', []]
            }.each do |words, expected|
              context "when the words are #{words.inspect}" do
                let(:sut) { described_class.new(words) }

                it { expect(reading).to eq(expected) }
              end
            end
          end

          describe 'a message after a name keeps its first sign' do
            [
              '* is a glob', '-x is a flag', "- one\n- two"
            ].each do |text|
              context "when the message is #{text.inspect}" do
                let(:sut) { described_class.new(['@', 'otter', text]) }

                it { expect(reading).to eq([['@ otter'], 'message', [text]]) }
              end
            end
          end

          context 'when the sentence is all -rm' do
            let(:sentence) { 'all -rm' }

            it('refuses') { expect { sut }.to raise_error(Refusal, RM) }
          end
        end

        describe '.starts?' do
          let(:sut) { described_class }
          let(:starts) { sut.starts?(words.split) }

          [
            ['ls', true],
            ['dom fig', true],
            ['don fig', true],
            ['@ fig.finch', true],
            ['fork oak ⑂ sprout', true],
            ['*finch*', true],
            ['-forks', true],
            ['-rm', true],
            ['on', true],
            ['rm', true],
            ['dom', false],
            ['don', false],
            ['doms', true],
            ['dons', true],
            ['local', false],
            ['set role nest', true],
            ['set role', false],
            ['local role nest', false],
            ['help', false],
            ['-h', false],
            ['--help', false],
            ['nobody', false],
            ['', false]
          ].each do |words, expected|
            context "when the words are #{words.inspect}" do
              let(:words) { words }

              it 'tells whether the words start a sentence' do
                expect(starts).to eq(expected)
              end
            end
          end
        end

        describe '#terms' do
          let(:sut) { described_class.new(%w[dom fig -nags fork oak ⑂ sprout]) }
          let(:terms) { sut.terms.map { [_1.kind, _1.name, _1.minus?] } }
          let(:kinds) do
            [
              ['dom', 'fig', false], ['nags', nil, true],
              ['fork', 'oak ⑂ sprout', false]
            ]
          end

          it 'gives each filter as its kind, name and minus' do
            expect(terms).to eq(kinds)
          end

          def term_pair(text)
            described_class.new([text]).terms.map { [_1.kind, _1.minus?] }.first
          end

          def filter(text) = described_class.new(text.split).terms.first

          [
            ['ls', ['ls', false]], ['*', ['*', false]], ['**?', ['**?', false]],
            ['*finch*', ['*finch*', false]], ['-*finch*', ['*finch*', true]],
            ['-fe*', ['fe*', true]], ['-forks', ['forks', true]]
          ].each do |text, pair|
            it("reads #{text}") { expect(term_pair(text)).to eq(pair) }
          end

          [
            ['solos', Filters::Filter.new('solos', nil, false)],
            ['idol kent', Filters::Filter.new('idol', 'kent', false)],
            ['solo fern', Filters::Filter.new('solo', 'fern', false)],
            ['don rec', Filters::Filter.new('don', 'rec', false)],
            ['-idol kent', Filters::Filter.new('idol', 'kent', true)],
            ['fork fe*', Filter.new('fork', 'fe*', false)],
            ['dom on', Filter.new('dom', 'on', false)],
            ['dom off', Filter.new('dom', 'off', false)],
            ['dom wake', Filter.new('dom', 'wake', false)],
            ['dom sort', Filter.new('dom', 'sort', false)]
          ].each do |text, term|
            it("filters #{text}") { expect(filter(text)).to eq(term) }
          end
        end

        describe '.filter_words' do
          let(:sut) { described_class }
          let(:listed) do
            'all doms dons ls solos idols forks nags loops color ' \
          'NAME solo NAME idol NAME fork NAME dom NAME don NAME'
          end

          it 'lists each filter, with NAME where it takes one' do
            expect(sut.filter_words).to eq(listed)
          end
        end

        describe '#list_only?' do
          let(:only) { described_class.new(%w[doms]) }
          let(:plain) { described_class.new(%w[ls]) }

          it('is true for doms') { expect(only).to be_list_only }
          it('is false for ls') { expect(plain).not_to be_list_only }
        end

        describe '.verbs' do
          let(:sut) { described_class }
          let(:listed) do
            'on off sort eli -rm rm color mv timeout new role gig plan cat ' \
          'migos locals riley todo plans cards rules todos'
          end

          it 'lists each command' do
            expect(sut.verbs).to eq(listed)
          end
        end
      end
    end
  end
end
