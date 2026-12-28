require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/notes/cat_command'
require_relative '../../../lib/dude/helpers/entry/sentence_command'
require_relative '../../../lib/dude/helpers/power/rm_command'
require_relative '../../../lib/dude/helpers/power/on_command'
require_relative '../../../lib/dude/helpers/power/off_command'
require_relative '../../../lib/dude/helpers/acts/sort_command'
require_relative '../../../lib/dude/helpers/notes/eli/command'
require_relative '../../../lib/dude/helpers/power/restore_command'
require_relative '../../../lib/dude/helpers/acts/color_command'
require_relative '../../../lib/dude/helpers/acts/move_command'
require_relative '../../../lib/dude/helpers/acts/timeout_command'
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
  'eli' => Dude::Helpers::Notes::Eli::Command,
  '-rm' => Dude::Helpers::Power::RestoreCommand,
  'rm' => Dude::Helpers::Power::RmCommand,
  'color' => Dude::Helpers::Acts::ColorCommand,
  'mv' => Dude::Helpers::Acts::MoveCommand,
  'timeout' => Dude::Helpers::Acts::TimeoutCommand,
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
  let(:registry) { Object.new }
  let(:actions) { Dude::Commands::COMMANDS }

  before do
    stub(terminal).warn
    stub(terminal).exit { |status| raise SystemExit.new(status) }
    stub(terminal).abort { |message| raise SystemExit.new(1, message) }
  end

  def guard(*except)
    (ROUTES.values - except).each { dont_allow(_1).new }
  end

  def quiet
    sut.call
  rescue SystemExit
    nil
  end

  def exit_error
    sut.call
    nil
  rescue SystemExit => e
    e
  end

  describe 'list only' do
    let(:words) { %w[doms] }
    let(:list) { Object.new }

    before do
      stub(Dude::Helpers::Views::ShowCommand).new(words, registry) { list }
      mock(list).call
      guard(Dude::Helpers::Views::ShowCommand)
      dont_allow(Dude::Helpers::Notes::LocalNamed).new
      dont_allow(terminal).warn
    end

    it('calls the list command') { sut.call }
    it('prints nothing') { sut.call }
  end

  describe 'dom cards' do
    let(:words) { %w[dom walter cards] }
    let(:cards) { Object.new }

    before do
      mock(Dude::Helpers::Notes::DomCards).new('walter', registry) { cards }
      mock(cards).call
      guard
    end

    it('prints the cards of the dom') { sut.call }
  end

  describe 'dom cards taken away' do
    let(:words) { %w[-dom walter cards] }
    let(:command) { Object.new }
    let(:section) { Dude::Helpers::Notes::SectionCommand }

    before do
      dont_allow(Dude::Helpers::Notes::DomCards).new
      stub(section).new(words, registry) { command }
      mock(command).call
      guard(section)
    end

    it('is not the cards of the dom') { sut.call }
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

        it("calls #{klass}") { sut.call }
      end
    end
  end

  describe '#call' do
    let(:text) { Dude::Helpers::Usage::TEXT }

    context 'when the sentence is dude otter rm' do
      let(:words) { %w[@ otter rm] }
      let(:command) { Object.new }

      before do
        stub(Dude::Helpers::Power::RmCommand).new(words, registry) { command }
        mock(command).call
        guard(Dude::Helpers::Power::RmCommand)
      end

      it('calls the command') { sut.call }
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

      it('defaults the name') { sut.call }
    end

    {
      'a command word after a name' =>
        [%w[@ dew help], 'help takes no name'],
      'a lone command word after a name' =>
        [%w[@ dew tcr], 'tcr takes no name'],
      'a lone command word after a set' =>
        [%w[loops recap], 'recap takes no name'],
      'a lone bar after a set' =>
        [%w[loops bar], 'bar takes one name'],
      'bar with a known word after a set' =>
        [%w[loops bar brain], 'bar takes one name'],
      'bar with a switch after a name' =>
        [%w[@ lark bar off], 'bar off takes no name'],
      'bar with a known word and a switch after a name' =>
        [%w[@ lark bar brain off], 'bar brain off takes no name'],
      'bar with the name of a piece and a switch after a name' =>
        [%w[@ lark bar context off], 'bar context off takes no name'],
      'bar after a set and a name' =>
        [%w[loops @ lark bar], 'bar takes one name']
    }.each do |name, (sentence, text)|
      context "when #{name}" do
        let(:words) { sentence }

        before do
          dont_allow(Dude::Dudes::Talk::Message).new
          guard
        end

        it('aborts') { expect { sut.call }.to raise_error(SystemExit, text) }
        it('exits 1') { expect(exit_error.status).to eq 1 }
      end
    end

    context 'when a command with a stray word comes after a set' do
      let(:words) { %w[loops on foo] }
      let(:text) { 'dude [NAME] on  # Bring a dude back with his session' }

      before do
        dont_allow(Dude::Dudes::Talk::Message).new
        guard
      end

      it('aborts') { expect { sut.call }.to raise_error(SystemExit, text) }
      it('exits 1') { expect(exit_error.status).to eq 1 }
    end

    context 'when the sort of a dom is unknown' do
      let(:words) { %w[dom zoo sort] }
      let(:sort) { Object.new }
      let(:error) { 'no label for zoo' }

      before do
        stub(actions['sort']).new(words, registry) { sort }
        stub(sort).call { raise Dude::Dom::Unknown, error }
        guard(actions['sort'])
      end

      it('aborts') { expect { sut.call }.to raise_error(SystemExit, error) }
      it('exits 1') { expect(exit_error.status).to eq 1 }
    end

    [
      %w[@ dew dudes list],
      %w[ls color gren],
      %w[@ otter color gren],
      %w[ls on],
      %w[off ls],
      %w[doms off],
      %w[doms dom fig off]
    ].each do |sentence|
      context "when the sentence is #{sentence.join(' ')}" do
        let(:words) { sentence }

        before do
          dont_allow(Dude::Dudes::Talk::Message).new
          mock(terminal).warn(text)
          guard
        end

        it('exits 1') { expect(exit_error.status).to eq 1 }
        it('prints the usage') { quiet }
      end
    end
  end

  describe 'bar of a name' do
    let(:bar) { Object.new }
    let(:selection) { Object.new }
    let(:words) { %w[@ lark bar] }
    let(:pieces) { [] }

    before do
      stub(Dude::Helpers::Selection).new(words, registry) { selection }
      stub(selection).dude_names { %w[lark] }
      mock(Dude::Bar).new { bar }
      mock(bar).named('lark', *pieces)
      guard
    end

    it('shows the bar of the name') { sut.call }

    context 'with pieces' do
      let(:words) { %w[@ lark bar brain models] }
      let(:pieces) { %w[brain models] }

      it('shows the pieces of the name') { sut.call }
    end

    context 'with the name of a piece' do
      let(:words) { %w[@ lark bar context models] }
      let(:pieces) { %w[context models] }

      it('shows the pieces by their name') { sut.call }
    end

    context 'with a piece and a word that is no piece' do
      let(:words) { %w[@ lark bar brain foo] }
      let(:pieces) { %w[brain foo] }

      it('passes the word that is no piece to the bar') { sut.call }
    end
  end

  describe 'bar words that are a message' do
    let(:words) { %w[@ dew bar is closed] }
    let(:command) { Object.new }
    let(:message) { Dude::Helpers::Acts::MessageCommand }

    before do
      dont_allow(Dude::Bar).new
      guard(message)
      mock(message).new(words, registry) { command }
      mock(command).call
    end

    it('sends the words as a message') { sut.call }
  end

  describe 'local of a name' do
    let(:local) { Object.new }

    {
      'after a name' => %w[@ walter local],
      'after a name beside a filter' => %w[@ walter solos local]
    }.each do |name, sentence|
      context "when local comes #{name}" do
        let(:words) { sentence }

        before do
          mock(Dude::Helpers::Notes::LocalNamed).new(words, registry) { local }
          mock(local).call
          guard
        end

        it("runs the local #{name}") { expect { sut.call }.not_to raise_error }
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

      it('runs the command') { sut.call }
    end

    context 'when local comes alone' do
      let(:words) { %w[local] }
      let(:command) { Object.new }
      let(:message) { Dude::Helpers::Acts::MessageCommand }

      before do
        guard(message)
        mock(message).new(words, registry) { command }
        mock(command).call
        dont_allow(Dude::Helpers::Notes::LocalNamed).new
      end

      it('runs the message command') { sut.call }
    end
  end

  describe 'edit of a key' do
    let(:write) { Object.new }

    context 'when a name comes first' do
      let(:words) { %w[@ walter edit role nest] }

      before do
        mock(Dude::Helpers::Notes::LocalEdit).new(words, registry) { write }
        mock(write).call
        guard
      end

      it('edits the key of that name') { sut.call }
    end

    context 'when no name comes' do
      let(:words) { %w[edit role nest] }

      before do
        mock(Dude::Helpers::Notes::LocalEdit).new(words, registry) { write }
        mock(write).call
        guard
      end

      it('edits the key of the caller') { sut.call }
    end

    context 'when a dom comes before the key' do
      let(:words) { %w[dom xvcd edit role nest] }

      it('is not an edit') { expect(sut).not_to be_edit }
    end
  end
end
