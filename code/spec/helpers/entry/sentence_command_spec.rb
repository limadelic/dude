require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/cli'
require_relative '../../../lib/dude/helpers/notes/cat_command'
require_relative '../../../lib/dude/helpers/entry/sentence_command'
require_relative '../../../lib/dude/helpers/power/rm_command'
require_relative '../../../lib/dude/helpers/power/on_command'
require_relative '../../../lib/dude/helpers/power/off_command'
require_relative '../../../lib/dude/helpers/acts/sort_command'
require_relative '../../../lib/dude/helpers/notes/eli_command'
require_relative '../../../lib/dude/helpers/power/restore_command'
require_relative '../../../lib/dude/helpers/acts/color_command'
require_relative '../../../lib/dude/helpers/acts/move_command'
require_relative '../../../lib/dude/helpers/new_command'
require_relative '../../../lib/dude/helpers/views/show_command'
require_relative '../../../lib/dude/helpers/acts/message_command'
require_relative '../../../lib/dude/helpers/notes/role_command'
require_relative '../../../lib/dude/helpers/notes/gig_command'
require_relative '../../../lib/dude/helpers/notes/plan_command'
require_relative '../../../lib/dude/helpers/notes/section_command'
require_relative '../../../lib/dude/helpers/entry/minion_sentence'
require_relative '../../examples/usage_examples'

ROUTES = {
  'on' => Dude::Helpers::Power::OnCommand,
  'off' => Dude::Helpers::Power::OffCommand,
  'sort' => Dude::Helpers::Acts::SortCommand,
  'eli' => Dude::Helpers::Notes::EliCommand,
  '-rm' => Dude::Helpers::Power::RestoreCommand,
  'rm' => Dude::Helpers::Power::RmCommand,
  'color' => Dude::Helpers::Acts::ColorCommand,
  'mv' => Dude::Helpers::Acts::MoveCommand,
  'new' => Dude::Helpers::NewCommand,
  'list' => Dude::Helpers::Views::ShowCommand,
  'message' => Dude::Helpers::Acts::MessageCommand,
  'role' => Dude::Helpers::Notes::RoleCommand,
  'gig' => Dude::Helpers::Notes::GigCommand,
  'plan' => Dude::Helpers::Notes::PlanCommand,
  'cat' => Dude::Helpers::Notes::CatCommand,
  'minion' => Dude::Helpers::Entry::MinionSentence,
  'riley' => Dude::Helpers::Notes::SectionCommand,
  'todo' => Dude::Helpers::Notes::SectionCommand,
  'todos' => Dude::Helpers::Notes::SectionCommand,
  'rules' => Dude::Helpers::Notes::SectionCommand,
  'plans' => Dude::Helpers::Notes::SectionCommand,
  'cards' => Dude::Helpers::Notes::SectionCommand,
  'locals' => Dude::Helpers::Notes::SectionCommand
}

SAMPLES = {
  'color' => %w[idol fig.finch color green],
  'mv' => %w[@ wren mv plum],
  'new' => %w[new dom zulu],
  'on' => %w[on @ dude],
  'off' => %w[off @ dude],
  'rm' => %w[rm @ dude],
  '-rm' => %w[-rm @ dude],
  'list' => []
}

describe Dude::Helpers::Entry::SentenceCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[ls] }
  let(:registry) { Object.new }
  let(:actions) { Dude::Commands::COMMANDS }

  describe 'list only' do
    let(:words) { %w[doms] }
    let(:list) { Object.new }

    before { stub(Dude::Helpers::Views::ShowCommand).new(words, registry) { list } }

    it 'sends the list to the list command' do
      mock(list).call
      sut.call
    end
  end

  describe 'routes' do
    let(:command) { Object.new }

    it 'pins every command word' do
      expect(ROUTES.keys).to match_array(Dude::Commands::COMMANDS.words)
    end

    ROUTES.each do |word, klass|
      context "when the word is #{word}" do
        let(:words) { SAMPLES.fetch(word, [word]) }

        before do
          (ROUTES.values - [klass]).each do |other|
            stub(other).new { Object.new }
          end
          mock(klass).new(words, registry) { command }
          mock(command).call
        end

        it "calls #{klass} for it" do
          sut.call
        end
      end
    end
  end

  describe '#call' do
    context 'when the sentence is dude otter rm' do
      let(:words) { %w[@ otter rm] }
      let(:command) { Object.new }

      before do
        stub(Dude::Helpers::Power::RmCommand).new(words, registry) { command }
        mock(command).call
      end

      it 'calls the command of the word' do
        sut.call
      end
    end

    context 'when a command word comes after a name' do
      let(:words) { %w[@ dew help] }

      it 'sends no message to the dude' do
        dont_allow(Dude::Dudes::Talk::Message).new
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'exits with 1' do
        expect_abort("help takes no name\n") { sut.call }
      end
    end

    context 'when a lone command word comes after a name' do
      let(:words) { %w[@ dew tcr] }

      it 'sends no message to the dude' do
        dont_allow(Dude::Dudes::Talk::Message).new
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'exits with 1' do
        expect_abort("tcr takes no name\n") { sut.call }
      end
    end

    context 'when a lone command word comes after a set' do
      let(:words) { %w[loops recap] }

      it 'sends no message to the dude' do
        dont_allow(Dude::Dudes::Talk::Message).new
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'exits with 1' do
        expect_abort("recap takes no name\n") { sut.call }
      end
    end

    context 'when a lone bar comes after a set' do
      let(:words) { %w[loops bar] }

      it('takes no name') { expect_abort("bar takes no name\n") { sut.call } }
    end

    context 'when bar comes with a known word after a set' do
      let(:words) { %w[loops bar brain] }

      it('takes no name') { expect_abort("bar takes no name\n") { sut.call } }
    end

    context 'when a subcommand of dudes comes after a name' do
      let(:words) { %w[@ dew dudes list] }

      it 'sends no message to the dude' do
        dont_allow(Dude::Dudes::Talk::Message).new
        expect { sut.call }.to raise_error(SystemExit)
      end

      it 'exits with 1' do
        expect { sut.call }.to output(/Usage: dude FILTERS/).to_stderr
          .and raise_error(SystemExit)
      end
    end

    context 'when the sort of a dom is unknown' do
      let(:words) { %w[dom zoo sort] }
      let(:sort) { Object.new }

      before do
        stub(actions['sort']).new(words, registry) { sort }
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

    [
      %w[ls color gren],
      %w[@ otter color gren],
      %w[ls on],
      %w[off ls],
      %w[doms off],
      %w[doms dom fig off]
    ].each do |sentence|
      context "when the sentence is #{sentence.join(' ')}" do
        let(:words) { sentence }

        it_behaves_like 'the usage'
      end
    end
  end
end
