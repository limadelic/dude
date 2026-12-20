require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/sentence_command'

describe Dude::Helpers::SentenceCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[silos] }
  let(:registry) { Object.new }
  let(:selection) { Object.new }
  let(:lists) { Object.new }
  let(:usage) { "Usage: dude FILTERS [COMMAND]\n" }

  before do
    stub(Dude::Helpers::Selection).new(words, registry) { selection }
    stub(selection).call
    stub(Dude::Helpers::ListCommand).new(words, registry) { lists }
    stub(lists).listed? { false }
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

    context 'when color is a filter of eli' do
      let(:words) { %w[color eli] }
      let(:lines) { ['0 of 1 fail'] }

      before { stub(check).failed? { false } }

      it 'checks the colored silos' do
        expect { sut.call }.to output("0 of 1 fail\n").to_stdout
      end
    end
  end

  describe 'doms' do
    let(:words) { %w[doms] }
    let(:doms) { Object.new }

    before { stub(Dude::Helpers::DomsCommand).new(words, registry) { doms } }

    it 'calls the doms command' do
      mock(doms).call
      sut.call
    end

    context 'when the doms command exits 1' do
      before { stub(doms).call { exit 1 } }

      it 'exits 1' do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end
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

    context 'when color is a filter of the silos' do
      let(:words) { %w[idols color] }

      it 'lists the colored silos' do
        mock(selection).call
        sut.call
      end
    end

    context 'when color is taken out of the silos' do
      let(:words) { %w[silos -color] }

      it 'lists the silos without color' do
        mock(selection).call
        sut.call
      end
    end

    context 'when on is given to a dom' do
      let(:words) { %w[dom fig on] }
      let(:switch) { Object.new }

      before do
        stub(Dude::Helpers::SwitchCommand).new(words, registry) { switch }
      end

      it 'turns the set on' do
        mock(switch).on
        sut.call
      end
    end

    context 'when on has no filter' do
      let(:words) { %w[on] }

      it_behaves_like 'the usage'
    end

    context 'when off has no filter' do
      let(:words) { %w[off] }

      it_behaves_like 'the usage'
    end

    context 'when a nags or loops list is in the sentence' do
      let(:words) { %w[dom bay nags] }

      before { stub(lists).listed? { true } }

      it 'lists the rows of the list command' do
        mock(lists).list
        sut.call
      end
    end

    context 'when off is given to a list' do
      let(:words) { %w[nags loops off] }

      before { stub(lists).listed? { true } }

      it 'clears the rows of the list command' do
        mock(lists).off
        sut.call
      end
    end

    context 'when rm takes numbers of a list' do
      let(:words) { %w[dom fig nags rm 2] }

      before { stub(lists).listed? { true } }

      it 'clears the numbered rows of the list command' do
        mock(lists).rm([2])
        sut.call
      end
    end

    context 'when rm of a list has no number' do
      let(:words) { %w[dom fig nags rm] }

      before { stub(lists).listed? { true } }

      it 'clears every row of the list command' do
        mock(lists).off
        sut.call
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

    context 'when sort is given to a dom' do
      let(:words) { %w[dom zoo sort] }
      let(:sort) { Object.new }

      before do
        stub(Dude::Helpers::SortCommand).new(words, registry) { sort }
      end

      it 'runs the sort of the set' do
        mock(sort).call
        sut.call
      end
    end

    context 'when sort has no filter' do
      let(:words) { %w[sort] }

      it_behaves_like 'the usage'
    end

    context 'when the sort of a dom is unknown' do
      let(:words) { %w[dom zoo sort] }
      let(:sort) { Object.new }

      before do
        stub(Dude::Helpers::SortCommand).new(words, registry) { sort }
        stub(sort).call do
          raise Dude::Dom::Unknown, 'dom error: no label for zoo'
        end
      end

      it 'aborts with the message' do
        expect { sut.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end
    end

    context 'when move is given a dom' do
      let(:words) { %w[silo wren move plum] }
      let(:move) { Object.new }

      before { stub(Dude::Helpers::MoveCommand).new(words, registry) { move } }

      it 'runs the move of the silos' do
        mock(move).call
        sut.call
      end
    end

    context 'when move has no filter' do
      let(:words) { %w[move plum] }

      it_behaves_like 'the usage'
    end

    context 'when move has no dom' do
      let(:words) { %w[silo wren move] }

      it_behaves_like 'the usage'
    end

    context 'when a color name is given' do
      let(:words) { %w[color green] }

      it_behaves_like 'the usage'
    end

    context 'when color paints the silos of a set' do
      let(:words) { %w[silos color green] }
      let(:paint) { Object.new }

      before do
        stub(Dude::Helpers::ColorCommand).new(words, registry) { paint }
      end

      it 'runs the color of the silos' do
        mock(paint).call
        sut.call
      end
    end

    context 'when rm takes silos out without a list' do
      let(:words) { %w[silo otter rm] }
      let(:retire) { Object.new }

      before do
        stub(Dude::Helpers::RetireCommand).new(words, registry) { retire }
      end

      it 'takes the silos out' do
        mock(retire).remove
        sut.call
      end
    end

    context 'when -rm brings silos back' do
      let(:words) { %w[silo otter -rm] }
      let(:retire) { Object.new }

      before do
        stub(Dude::Helpers::RetireCommand).new(words, registry) { retire }
      end

      it 'brings the silos back' do
        mock(retire).restore
        sut.call
      end
    end

    context 'when -rm has no filter' do
      let(:words) { %w[-rm] }

      it_behaves_like 'the usage'
    end

    context 'when rm has no filter' do
      let(:words) { %w[rm] }

      it_behaves_like 'the usage'
    end

    context 'when rm has a number and no list' do
      let(:words) { %w[silo otter rm 3] }

      it_behaves_like 'the usage'
    end

    context 'when a minus filter is the only word' do
      let(:words) { %w[-forks] }

      it 'lists the silos of the set' do
        mock(selection).call
        sut.call
      end
    end

    context 'when a word left over is no command' do
      let(:words) { %w[nags on it] }

      it_behaves_like 'the usage'
    end

    context 'when off is given to silos' do
      let(:words) { %w[silos off] }
      let(:switch) { Object.new }

      before do
        stub(Dude::Helpers::SwitchCommand).new(words, registry) { switch }
      end

      it 'turns the set off' do
        mock(switch).off
        sut.call
      end
    end

    context 'when off is given to color' do
      let(:words) { %w[color off] }

      it_behaves_like 'the usage'
    end

    context 'when off is given to a silo in color' do
      let(:words) { %w[silo otter color off] }

      it_behaves_like 'the usage'
    end

    context 'when off is given to a set in color' do
      let(:words) { %w[silos color off] }

      it_behaves_like 'the usage'
    end

    context 'when off is given to a minus color' do
      let(:words) { %w[silos -color off] }
      let(:switch) { Object.new }

      before do
        stub(Dude::Helpers::SwitchCommand).new(words, registry) { switch }
      end

      it 'turns the set off' do
        mock(switch).off
        expect { sut.call }.not_to raise_error
      end
    end

    context 'when off is given to a color with another filter' do
      let(:words) { %w[silos color forks off] }
      let(:switch) { Object.new }

      before do
        stub(Dude::Helpers::SwitchCommand).new(words, registry) { switch }
      end

      it 'turns the set off' do
        mock(switch).off
        expect { sut.call }.not_to raise_error
      end
    end

    context 'when on is given to a color' do
      let(:words) { %w[silos color on] }
      let(:switch) { Object.new }

      before do
        stub(Dude::Helpers::SwitchCommand).new(words, registry) { switch }
      end

      it 'turns the set on' do
        mock(switch).on
        expect { sut.call }.not_to raise_error
      end
    end

    context 'when rm is given to color' do
      let(:words) { %w[color rm 1] }

      it_behaves_like 'the usage'
    end

    context 'when off is given to a minus filter' do
      let(:words) { %w[silos -nags off] }
      let(:switch) { Object.new }

      before do
        stub(Dude::Helpers::SwitchCommand).new(words, registry) { switch }
      end

      it 'turns the set off' do
        mock(switch).off
        sut.call
      end
    end

    context 'when off is given a dom with a minus filter' do
      let(:words) { %w[dom fig -forks off] }
      let(:switch) { Object.new }

      before do
        stub(Dude::Helpers::SwitchCommand).new(words, registry) { switch }
      end

      it 'turns the set off' do
        mock(switch).off
        sut.call
      end
    end

    context 'when sort has another filter' do
      let(:words) { %w[dom zoo forks sort] }
      let(:sort) { Object.new }

      before do
        stub(Dude::Helpers::SortCommand).new(words, registry) { sort }
      end

      it 'runs the sort of the set' do
        mock(sort).call
        sut.call
      end
    end

    context 'when sort is given to silos' do
      let(:words) { %w[silos sort] }
      let(:sort) { Object.new }

      before do
        stub(Dude::Helpers::SortCommand).new(words, registry) { sort }
      end

      it 'runs the sort of the set' do
        mock(sort).call
        sut.call
      end
    end

    context 'when silo has check before the name' do
      let(:words) { %w[silo check fig.finch] }

      it_behaves_like 'the usage'
    end

    context 'when new is given' do
      let(:words) { %w[new solo robin dom fig] }
      let(:new_command) { Object.new }

      before do
        stub(Dude::Helpers::NewCommand).new(words, registry) { new_command }
      end

      it 'calls the new command' do
        mock(new_command).call
        sut.call
      end
    end

    [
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
