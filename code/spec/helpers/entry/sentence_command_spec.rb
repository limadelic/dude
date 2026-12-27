require_relative '../../spec_helper'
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

USAGE = "Usage: dude FILTERS [COMMAND]\n"

describe Dude::Helpers::Entry::SentenceCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:registry) { Object.new }
  let(:actions) { Dude::Commands::COMMANDS }
  let(:code) do
    sut.call
    0
  rescue SystemExit => e
    e.status
  end

  def guard(*except)
    (ROUTES.values - except).each { dont_allow(_1).new }
  end

  describe 'list only' do
    let(:words) { %w[doms] }
    let(:list) { Object.new }

    before do
      stub(Dude::Helpers::Views::ShowCommand).new(words, registry) { list }
      mock(list).call
      guard(Dude::Helpers::Views::ShowCommand)
      dont_allow(Dude::Helpers::Notes::LocalNamed).new
    end

    it('calls the list command') { expect(code).to eq 0 }

    it('prints nothing for doms') do
      expect { code }.to output('').to_stderr
    end
  end

  describe 'routes' do
    let(:command) { Object.new }
    let(:keys) { ROUTES.keys }

    before { dont_allow(Dude::Helpers::Notes::LocalNamed).new }

    it('pins every command word') { expect(keys).to match_array(actions.words) }

    ROUTES.each do |word, klass|
      context "when the word is #{word}" do
        let(:words) { SAMPLES.fetch(word, [word]) }

        before do
          (ROUTES.values - [klass]).each do |other|
            stub(other).new(words, registry) { Object.new }
          end
          mock(klass).new(words, registry) { command }
          mock(command).call
        end

        it("calls #{klass}") { expect(code).to eq 0 }

        it("prints nothing for #{word}") do
          expect { code }.to output('').to_stderr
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
        guard(Dude::Helpers::Power::RmCommand)
      end

      it('calls the command') { expect(code).to eq 0 }

      it('prints nothing for @ otter rm') do
        expect { code }.to output('').to_stderr
      end
    end

    context 'when on comes with no name' do
      let(:words) { %w[on] }
      let(:command) { Object.new }
      let(:on_command) { Dude::Helpers::Power::OnCommand }

      before do
        mock(on_command).new(%w[on @ dude], registry) { command }
        mock(command).call
        guard(on_command)
      end

      it('defaults the name') { expect(code).to eq 0 }

      it('prints nothing for on') do
        expect { code }.to output('').to_stderr
      end
    end

    {
      'a command word after a name' =>
        [%w[@ dew help], "help takes no name\n"],
      'a lone command word after a name' =>
        [%w[@ dew tcr], "tcr takes no name\n"],
      'a lone command word after a set' =>
        [%w[loops recap], "recap takes no name\n"],
      'a lone bar after a set' =>
        [%w[loops bar], "bar takes no name\n"],
      'bar with a known word after a set' =>
        [%w[loops bar brain], "bar takes no name\n"],
      'a subcommand of dudes after a name' =>
        [%w[@ dew dudes list], USAGE]
    }.each do |name, (sentence, text)|
      context "when #{name}" do
        let(:words) { sentence }

        before do
          dont_allow(Dude::Dudes::Talk::Message).new
          guard
        end

        context 'with the status' do
          before { $stderr = StringIO.new }
          after { $stderr = STDERR }

          it("exits 1 on #{sentence.join(' ')}") { expect(code).to eq 1 }
        end

        it("prints the text on #{sentence.join(' ')}") do
          expect { code }.to output(text).to_stderr
        end
      end
    end

    context 'when the sort of a dom is unknown' do
      let(:words) { %w[dom zoo sort] }
      let(:sort) { Object.new }
      let(:error) { 'dom error: no label for zoo' }

      before do
        stub(actions['sort']).new(words, registry) { sort }
        stub(sort).call { raise Dude::Dom::Unknown, error }
        guard(actions['sort'])
      end

      context 'with the status' do
        before { $stderr = StringIO.new }
        after { $stderr = STDERR }

        it('exits 1 on dom zoo sort') { expect(code).to eq 1 }
      end

      it('prints the error on dom zoo sort') do
        expect { code }.to output("#{error}\n").to_stderr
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

        before { guard }

        context 'with the status' do
          before { $stderr = StringIO.new }
          after { $stderr = STDERR }

          it("exits 1 on #{sentence.join(' ')}") { expect(code).to eq 1 }
        end

        it("prints the usage on #{sentence.join(' ')}") do
          expect { code }.to output(USAGE).to_stderr
        end
      end
    end
  end

  describe 'local of a name' do
    let(:local) { Object.new }

    {
      'after a name' => %w[@ walter local],
      'after a name beside a filter' => %w[@ walter cores local]
    }.each do |name, sentence|
      context "when local comes #{name}" do
        let(:words) { sentence }

        before do
          mock(Dude::Helpers::Notes::LocalNamed).new(words, registry) { local }
          mock(local).call
          guard
        end

        it("runs the local on #{sentence.join(' ')}") { expect(code).to eq 0 }

        it("prints nothing on #{sentence.join(' ')}") do
          expect { code }.to output('').to_stderr
        end
      end
    end

    context 'when another command comes with local after a name' do
      let(:words) { %w[@ walter new local] }
      let(:command) { Object.new }

      before do
        stub(Dude::Helpers::NewCommand).new(words, registry) { command }
        mock(command).call
        guard(Dude::Helpers::NewCommand)
        dont_allow(Dude::Helpers::Notes::LocalNamed).new
      end

      it('runs the command') { expect(code).to eq 0 }

      it('prints nothing on @ walter new local') do
        expect { code }.to output('').to_stderr
      end
    end
  end
end
