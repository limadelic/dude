require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/sentence_command'

describe Dude::Helpers::SentenceCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[silos] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:usage) { "Usage: dude FILTERS [COMMAND]\n" }

  before do
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).call
  end

  shared_examples 'the usage' do
    it 'prints the usage to stderr and exits 1' do
      expect do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output(usage).to_stderr
    end
  end

  describe 'eli' do
    let(:words) { %w[silos eli] }
    let(:blocks) { [['🦋 moth', [['moth.wasp', '  moth.wasp']]]] }
    let(:check) { Object.new }
    let(:lines) do
      ['🦋 moth', '  moth.wasp', '    local/x has a date', '1 of 2 fail']
    end

    before do
      stub(selection).blocks { blocks }
      stub(Dude::Silo::EliCheck).new(blocks) { check }
      stub(check).lines { lines }
    end

    context 'when a silo fails' do
      before { stub(check).failed? { true } }

      it 'prints the lines and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("#{lines.join("\n")}\n").to_stdout
      end
    end

    context 'when no silo fails' do
      let(:lines) { ['0 of 1 fail'] }

      before { stub(check).failed? { false } }

      it 'prints the count and exits 0' do
        expect { sut.call }.to output("0 of 1 fail\n").to_stdout
      end
    end

    context 'when a color is a filter' do
      let(:words) { %w[color eli] }

      it_behaves_like 'the usage'
    end
  end

  describe '#call' do
    context 'when filters only narrow the silos' do
      let(:words) { %w[dom fig forks] }

      it 'lists the silos of the set' do
        mock(selection).call
        sut.call
      end
    end

    context 'when nags is the only filter' do
      let(:words) { %w[nags] }
      let(:nags_list) { Object.new }

      before do
        stub(Dude::Nags::List).new { nags_list }
        stub(nags_list).call { ['1  bay.reed  19d  permission:'] }
      end

      it 'prints the numbered nags' do
        expect {
          sut.call
        }.to output("1  bay.reed  19d  permission:\n").to_stdout
      end
    end

    context 'when loops is the only filter' do
      let(:words) { %w[loops] }
      let(:loops_list) { Object.new }

      before do
        stub(Dude::Loops::List).new { loops_list }
        stub(loops_list).call { ['1  dune.sage  At 9:00 AM  sweep'] }
      end

      it 'prints the numbered loops' do
        expect {
          sut.call
        }.to output("1  dune.sage  At 9:00 AM  sweep\n").to_stdout
      end
    end

    context 'when silo NAME is the only filter' do
      let(:words) { %w[silo fig.finch] }
      let(:report) { Object.new }

      before do
        stub(Dude::Silo::Report).new('fig.finch') { report }
        stub(report).call { ['ok state: idle pid 4242'] }
        stub(report).ok? { true }
      end

      it 'prints the check of the silo' do
        expect { sut.call }.to output("ok state: idle pid 4242\n").to_stdout
      end
    end

    context 'when a check of the silo is not ok' do
      let(:words) { %w[silo fig.finch] }
      let(:report) { Object.new }

      before do
        stub(Dude::Silo::Report).new('fig.finch') { report }
        stub(report).call { ['bad state: no session named fig.finch'] }
        stub(report).ok? { false }
      end

      it 'exits 1' do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end
    end

    context 'when don NAME is the only filter' do
      let(:words) { %w[don alpha] }
      let(:store) { Object.new }
      let(:silo_list) { Object.new }

      before do
        stub(Dude::Dom::Store).new(registry) { store }
        stub(store).verify!('alpha')
        stub(Dude::Silo::List).new { silo_list }
        stub(silo_list).dons('alpha') { 'sancho' }
      end

      it 'prints the don of the dom' do
        expect { sut.call }.to output("sancho\n").to_stdout
      end
    end

    context 'when off is given to nags' do
      let(:words) { %w[nags off] }
      let(:rows) { [['sonos', '1h', 'stuck', '/fixture/a/state.json', false]] }
      let(:remover) { Object.new }

      before do
        stub(Dude::Nags::List).new { Struct.new(:rows).new(rows) }
        stub(Dude::Nags::Remove).new(rows) { remover }
      end

      it 'clears every listed nag' do
        mock(remover).call([1]) { [] }
        sut.call
      end
    end

    context 'when off prints the attach line of a waiting nag' do
      let(:words) { %w[nags off] }
      let(:rows) { [['sonos', '1h', 'stuck', '/fixture/a/state.json', true]] }
      let(:remover) { Object.new }

      before do
        stub(Dude::Nags::List).new { Struct.new(:rows).new(rows) }
        stub(Dude::Nags::Remove).new(rows) { remover }
        stub(remover).call([1]) {
          ['nags: 1 waits on a prompt, attach to answer']
        }
      end

      it 'prints the attach line' do
        expect { sut.call }.to output(
          "nags: 1 waits on a prompt, attach to answer\n"
        ).to_stdout
      end
    end

    context 'when rm takes numbers of nags' do
      let(:words) { %w[nags rm 1 3] }
      let(:rows) { [Object.new, Object.new, Object.new] }
      let(:remover) { Object.new }

      before do
        stub(Dude::Nags::List).new { Struct.new(:rows).new(rows) }
        stub(Dude::Nags::Remove).new(rows) { remover }
      end

      it 'clears the numbered nags' do
        mock(remover).call([1, 3]) { [] }
        sut.call
      end
    end

    context 'when a nag number is not listed' do
      let(:words) { %w[nags rm 9] }
      let(:remover) { Object.new }

      before do
        stub(Dude::Nags::List).new { Struct.new(:rows).new([]) }
        stub(Dude::Nags::Remove).new([]) { remover }
        stub(remover).call([9]) do
          raise Dude::Nags::Remove::Error, 'nags error: no nag 9'
        end
      end

      it 'prints the error and exits 1' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("nags error: no nag 9\n").to_stderr
      end
    end

    context 'when off is given to loops' do
      let(:words) { %w[loops off] }
      let(:rows) { [['nag', 'Every 10 minutes', 'ping', '146042a8', 'sess']] }
      let(:remover) { Object.new }

      before do
        stub(Dude::Loops::List).new { Struct.new(:rows).new(rows) }
        stub(Dude::Loops::Remove).new(rows) { remover }
      end

      it 'removes every listed loop' do
        mock(remover).call([1])
        sut.call
      end
    end

    context 'when rm takes numbers of loops' do
      let(:words) { %w[loops rm 1] }
      let(:rows) { [['nag', 'Every 10 minutes', 'ping', '146042a8', 'sess']] }
      let(:remover) { Object.new }

      before do
        stub(Dude::Loops::List).new { Struct.new(:rows).new(rows) }
        stub(Dude::Loops::Remove).new(rows) { remover }
      end

      it 'removes the numbered loop' do
        mock(remover).call([1])
        sut.call
      end
    end

    context 'when sort is given to a dom' do
      let(:words) { %w[dom zoo sort] }
      let(:sort) { Object.new }

      before { stub(Dude::Dom::Sort).new('zoo') { sort } }

      it 'runs the sort for the dom' do
        mock(sort).call
        sut.call
      end
    end

    context 'when the sort of a dom is unknown' do
      let(:words) { %w[dom zoo sort] }
      let(:sort) { Object.new }

      before do
        stub(Dude::Dom::Sort).new('zoo') { sort }
        stub(sort).call { raise Dude::Dom::Unknown, 'dom error: no ~/dom/zoo*' }
      end

      it 'aborts with the message' do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end
    end

    context 'when a color is a filter' do
      let(:words) { %w[silos color green] }

      it_behaves_like 'the usage'
    end

    context 'when a color is taken out of the filters' do
      let(:words) { %w[silos -color color green] }

      it_behaves_like 'the usage'
    end

    context 'when a minus filter is the only word' do
      let(:words) { %w[-forks] }

      it_behaves_like 'the usage'
    end

    context 'when a word left over is no command' do
      let(:words) { %w[nags on it] }

      it_behaves_like 'the usage'
    end

    context 'when off is given to silos' do
      let(:words) { %w[silos off] }

      it_behaves_like 'the usage'
    end

    context 'when off is given to a dom with nags' do
      let(:words) { %w[dom bay nags off] }

      it_behaves_like 'the usage'
    end

    context 'when sort has another filter' do
      let(:words) { %w[dom zoo forks sort] }

      it_behaves_like 'the usage'
    end

    context 'when sort is given to silos' do
      let(:words) { %w[silos sort] }

      it_behaves_like 'the usage'
    end

    context 'when silo has check before the name' do
      let(:words) { %w[silo check fig.finch] }

      it_behaves_like 'the usage'
    end

    context 'when a command has no action yet' do
      let(:words) { %w[silo fig.finch move plum] }

      it_behaves_like 'the usage'
    end

    context 'when on is given' do
      let(:words) { %w[dom fig on] }

      it_behaves_like 'the usage'
    end

    context 'when new is given' do
      let(:words) { %w[new solo robin dom fig] }

      it_behaves_like 'the usage'
    end

    [
      %w[silos color],
      %w[silos -color],
      %w[silo fig bogus],
      %w[forks core],
      %w[forks idol],
      %w[silos fork],
      %w[nags don],
      %w[forks nag]
    ].each do |sentence|
      context "when the sentence is #{sentence.join(' ')}" do
        let(:words) { sentence }

        it_behaves_like 'the usage'
      end
    end
  end
end
