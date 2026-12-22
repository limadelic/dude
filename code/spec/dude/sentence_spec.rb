require_relative '../spec_helper'
require_relative '../../lib/dude/sentence'

describe Dude::Sentence do
  let(:sut) { described_class.new(sentence.split) }
  let(:reading) { [sut.filters, sut.command, sut.words] }

  [
    ['silos', ['silos'], 'list', []],
    ['dom fig forks', ['dom fig', 'forks'], 'list', []],
    ['forks dom fig', ['forks', 'dom fig'], 'list', []],
    ['silos -color', ['silos', '-color'], 'list', []],
    ['silos color forks', ['silos', 'color', 'forks'], 'list', []],
    ['silos color', ['silos', 'color'], 'list', []],
    ['color', [], 'color', []],
    ['color red', [], 'color', %w[red]],
    ['color forks', ['color', 'forks'], 'list', []],
    ['color silo lark', ['color', 'silo lark'], 'list', []],
    ['color off', ['color'], 'off', []],
    ['color on', ['color'], 'on', []],
    ['dom fig on', ['dom fig'], 'on', []],
    ['on dom fig', ['dom fig'], 'on', []],
    ['dom fig -forks off', ['dom fig', '-forks'], 'off', []],
    ['silo otter rm', ['silo otter'], 'rm', []],
    ['silo otter -rm', ['silo otter'], '-rm', []],
    ['dom fig forks rm', ['dom fig', 'forks'], 'rm', []],
    ['loops rm 1 3 4', ['loops'], 'rm', %w[1 3 4]],
    ['nags off', ['nags'], 'off', []],
    ['dom fig nags forks off', ['dom fig', 'nags', 'forks'], 'off', []],
    ['dom fig sort', ['dom fig'], 'sort', []],
    ['idols *kent* color green', ['idols', '*kent*'], 'color', %w[green]],
    ['silos -color color green', ['silos', '-color'], 'color', %w[green]],
    ['silo wren mv plum', ['silo wren'], 'mv', %w[plum]],
    ['dom fig eli', ['dom fig'], 'eli', []],
    ['new solo robin dom fig', ['dom fig'], 'new', %w[solo robin]],
    ['dom fig new solo robin', ['dom fig'], 'new', %w[solo robin]],
    ['new fork feat silo otter', ['silo otter'], 'new', %w[fork feat]],
    ['silo otter new fork feat', ['silo otter'], 'new', %w[fork feat]],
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
    ['new dom zulu 🦓', [], 'new', ['dom', 'zulu', '🦓']],
    ['new dom fig ⑂ feat', [], 'new', ['dom', 'fig', '⑂', 'feat']],
    ['nags on it', ['nags'], 'message', %w[on it]],
    [
      'nags I just logged in again, continue', ['nags'], 'message',
      ['I', 'just', 'logged', 'in', 'again,', 'continue']
    ],
    ['dom fig off please', ['dom fig'], 'message', %w[off please]],
    ['dom fig robin new solo', ['dom fig'], 'message', %w[robin new solo]],
    ['fork wren ⑂ feat off', ['fork wren ⑂ feat'], 'off', []],
    ['off fork wren ⑂ feat', ['fork wren ⑂ feat'], 'off', []],
    [
      'silo wren ⑂ feat hi there', ['silo wren ⑂ feat'], 'message', %w[hi there]
    ],
    ['silos -fork wren ⑂ feat', ['silos', '-fork wren ⑂ feat'], 'list', []],
    ['silos -fork', ['silos', '-forks'], 'list', []],
    ['dons -fork', ['dons', '-forks'], 'list', []],
    ['dons -bogus', [], 'usage', []],
    ['silo wren ⑂ feat mv plum', ['silo wren ⑂ feat'], 'mv', %w[plum]],
    ['mv wren ⑂ feat', [], 'mv', %w[wren ⑂ feat]],
    ['silo wren mv dom fig', ['silo wren'], 'mv', %w[dom fig]],
    ['mv dom fig silo wren', ['silo wren'], 'mv', %w[dom fig]],
    ['silo wren mv dom fig ⑂ feat', ['silo wren'], 'mv', %w[dom fig ⑂ feat]],
    [
      'forks d* mv dom fig fork feat', ['forks', 'd*'], 'mv',
      %w[dom fig fork feat]
    ],
    ['mv dom fig fork feat', [], 'mv', %w[dom fig fork feat]],
    [
      'silo otter mv dom fig please', ['silo otter'], 'message',
      %w[mv dom fig please]
    ],
    ['dom fig new fork wren ⑂ feat', ['dom fig'], 'new', %w[fork wren ⑂ feat]],
    ['dom', [], 'message', ['dom']],
    ['move', [], 'message', ['move']],
    ['silo otter move fig', ['silo otter'], 'message', %w[move fig]],
    ['silos don fig', ['silos', 'don fig'], 'list', []],
    ['dom on', ['dom on'], 'list', []],
    ['doms', ['doms'], 'list', []],
    ['forks doms', ['forks', 'doms'], 'list', []],
    ['doms fork feat', ['doms', 'fork feat'], 'list', []],
    ['doms -fig* dom fig', ['doms', '-fig*', 'dom fig'], 'list', []],
    ['doms dom fig off', ['doms', 'dom fig'], 'off', []],
    ['doms fig', ['doms'], 'message', ['fig']],
    ['cat', [], 'cat', []],
    ['cat todo', [], 'cat', ['todo']],
    ['silo heron cat', ['silo heron'], 'message', %w[cat]],
    ['silo heron cat todo', ['silo heron'], 'message', %w[cat todo]],
    ['nags cat', ['nags'], 'message', %w[cat]]
  ].each do |text, filters, command, words|
    context "when the sentence is #{text}" do
      let(:sentence) { text }

      it 'reads the filters, command and words' do
        expect(reading).to eq([filters, command, words])
      end
    end
  end

  context 'when the full name is one quoted word' do
    let(:sut) { described_class.new(['silo', 'wren ⑂ feat', 'off']) }

    it 'reads the filter and the command' do
      expect(reading).to eq([['silo wren ⑂ feat'], 'off', []])
    end
  end

  context 'when a command comes first and a word is left over' do
    let(:sentence) { 'on it' }

    it 'is the usage' do
      expect(sut.command).to eq('usage')
    end
  end

  context 'when a color is not one of the colors' do
    let(:sentence) { 'silo otter color mauve' }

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
    let(:sentence) { 'silos color gren' }

    it 'has no filters and is the usage' do
      expect(reading).to eq([[], 'usage', []])
    end
  end

  context 'when a minus color is followed by words' do
    let(:sentence) { 'silos -color hi' }

    it 'is a message to the silos' do
      expect(reading).to eq([['silos', '-color'], 'message', ['hi']])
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

  context 'when mv has no dom' do
    let(:sentence) { 'silo wren mv' }

    it 'is a message' do
      expect(sut.command).to eq('message')
    end
  end

  context 'when new solo has no name' do
    let(:sentence) { 'dom fig new solo' }

    it 'is a message' do
      expect(sut.command).to eq('message')
    end
  end

  describe '.starts?' do
    let(:sut) { described_class }
    let(:starts) { sut.starts?(words.split) }

    [
      ['silos', true],
      ['dom fig', true],
      ['don fig', true],
      ['silo fig.finch', true],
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

    it 'gives each filter as its kind, name and minus' do
      expect(sut.terms.map { |term| [term.kind, term.name, term.minus?] })
        .to eq(
          [
            ['dom', 'fig', false], ['nags', nil, true],
            ['fork', 'oak ⑂ sprout', false]
          ]
        )
    end
  end

  describe '.filter_words' do
    let(:sut) { described_class }

    it 'lists each filter, with NAME where it takes one' do
      expect(sut.filter_words).to eq(
        'doms dons silos cores solos idols forks nags loops color silo NAME ' \
        'core NAME solo NAME idol NAME fork NAME dom NAME don NAME'
      )
    end
  end

  describe '.command_words' do
    let(:sut) { described_class }

    it 'lists each command' do
      expect(sut.command_words).to eq(
        'on off sort eli -rm rm color mv new role gig cat ' \
        'riley todo rules plans'
      )
    end
  end
end
