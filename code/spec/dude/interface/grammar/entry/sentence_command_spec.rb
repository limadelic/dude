require_relative '../../../../spec_helper'
require_relative(
  '../../../../../lib/dude/interface/grammar/entry/sentence_command'
)
require_relative '../../../../../lib/dude/interface/commands/notes/cat_command'
require_relative '../../../../../lib/dude/interface/commands/power/rm_command'
require_relative '../../../../../lib/dude/interface/commands/power/on_command'
require_relative '../../../../../lib/dude/interface/commands/power/off_command'
require_relative '../../../../../lib/dude/interface/commands/acts/sort_command'
require_relative '../../../../../lib/dude/interface/commands/notes/eli/command'
require_relative(
  '../../../../../lib/dude/interface/commands/power/restore_command'
)
require_relative '../../../../../lib/dude/interface/commands/acts/color_command'
require_relative '../../../../../lib/dude/interface/commands/acts/migos_command'
require_relative '../../../../../lib/dude/interface/commands/acts/move_command'
require 'dude/interface/commands/acts/timeout_command'
require_relative '../../../../../lib/dude/interface/commands/new_command'
require_relative '../../../../../lib/dude/interface/commands/views/show_command'
require 'dude/interface/commands/acts/message_command'
require_relative '../../../../../lib/dude/interface/commands/notes/role_command'
require_relative '../../../../../lib/dude/interface/commands/notes/gig_command'
require_relative '../../../../../lib/dude/interface/commands/notes/plan_command'
require 'dude/interface/commands/notes/section_command'
require_relative(
  '../../../../../lib/dude/interface/grammar/entry/minion_sentence'
)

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

module Dude
  module Interface
    module Grammar
      module Entry
        describe SentenceCommand do
          table = {
            'on' => Commands::Power::OnCommand,
            'off' => Commands::Power::OffCommand,
            'sort' => Commands::Acts::SortCommand,
            'eli' => Commands::Notes::Eli::Command,
            '-rm' => Commands::Power::RestoreCommand,
            'rm' => Commands::Power::RmCommand,
            'color' => Commands::Acts::ColorCommand,
            'mv' => Commands::Acts::MoveCommand,
            'timeout' => Commands::Acts::TimeoutCommand,
            'new' => Commands::NewCommand,
            'list' => Commands::Views::ShowCommand,
            'message' => Commands::Acts::MessageCommand,
            'role' => Commands::Notes::RoleCommand,
            'gig' => Commands::Notes::GigCommand,
            'plan' => Commands::Notes::PlanCommand,
            'cat' => Commands::Notes::CatCommand,
            'migos' => Commands::Acts::MigosCommand,
            'minion' => MinionSentence,
            'riley' => Commands::Notes::SectionCommand,
            'todo' => Commands::Notes::SectionCommand,
            'todos' => Commands::Notes::SectionCommand,
            'rules' => Commands::Notes::SectionCommand,
            'plans' => Commands::Notes::SectionCommand,
            'cards' => Commands::Notes::SectionCommand,
            'locals' => Commands::Notes::SectionCommand
          }

          let(:routes) { table }
          let(:sut) { described_class.new(words, registry) }
          let(:registry) { Object.new }

          before do
            stub(Terminal).warn
            stub(Terminal).exit { |status| raise SystemExit.new(status) }
            stub(Terminal).abort { |message| raise SystemExit.new(1, message) }
          end

          def guard(*except)
            (routes.values - except).each { dont_allow(_1).new }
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
              stub(Commands::Views::ShowCommand).new(words, registry) do
                list
              end
              mock(list).call
              guard(Commands::Views::ShowCommand)
              dont_allow(Commands::Notes::LocalNamed).new
              dont_allow(Terminal).warn
            end

            it('calls the list command') { sut.call }
            it('prints nothing') { sut.call }
          end

          describe 'dom cards' do
            let(:words) { %w[dom walter cards] }
            let(:cards) { Object.new }

            before do
              mock(Dudes::Dom::Cards).new('walter', registry) { cards }
              mock(cards).call
              guard
            end

            it('prints the cards of the dom') { sut.call }
          end

          describe 'dom cards taken away' do
            let(:words) { %w[-dom walter cards] }
            let(:command) { Object.new }

            before do
              dont_allow(Dudes::Dom::Cards).new
              stub(Commands::Notes::SectionCommand)
                .new(words, registry) { command }
              mock(command).call
              guard(Commands::Notes::SectionCommand)
            end

            it('is not the cards of the dom') { sut.call }
          end

          describe 'doms switch' do
            let(:switch) { Object.new }
            let(:doms) { Object.new }

            before do
              stub(Commands::Power::DomsSwitch).new(anything, registry) { doms }
              stub(doms).dudes { %w[reed] }
              stub(Commands::Power::SwitchCommand)
                .new(words, registry, dudes: %w[reed]) { switch }
              guard
            end

            context 'when the sentence is off' do
              let(:words) { %w[doms rec* off] }

              before { mock(switch).off }

              it('switches off the dudes of the doms once') { sut.call }
            end

            context 'when the sentence is on' do
              let(:words) { %w[doms rec* on] }

              before { mock(switch).on }

              it('switches on the dudes of the doms once') { sut.call }
            end
          end

          describe 'routes' do
            let(:command) { Object.new }
            let(:keys) { routes.keys }

            before { dont_allow(Commands::Notes::LocalNamed).new }

            it('pins every command word') do
              expect(keys).to match_array(Commands::COMMANDS.words)
            end

            table.each do |word, klass|
              context "when the word is #{word}" do
                let(:words) { SAMPLES.fetch(word, [word]) }

                before do
                  (routes.values - [klass]).each do |other|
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
            context 'when the sentence is dude otter rm' do
              let(:words) { %w[@ otter rm] }
              let(:command) { Object.new }

              before do
                stub(Commands::Power::RmCommand).new(words, registry) do
                  command
                end
                mock(command).call
                guard(Commands::Power::RmCommand)
              end

              it('calls the command') { sut.call }
            end

            context 'when on comes with no name' do
              let(:words) { %w[on] }
              let(:command) { Object.new }

              before do
                mock(Commands::Power::OnCommand)
                  .new(%w[on @ dude], registry) { command }
                mock(command).call
                guard(Commands::Power::OnCommand)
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
                  dont_allow(Dudes::Talk::Message).new
                  guard
                end

                it('aborts') do
                  expect { sut.call }.to raise_error(SystemExit, text)
                end
                it('exits 1') { expect(exit_error.status).to eq 1 }
              end
            end

            context 'when a command with a stray word comes after a set' do
              let(:words) { %w[loops on foo] }
              let(:text) do
                'dude [NAME] on  # Bring a dude back with his session'
              end

              before do
                dont_allow(Dudes::Talk::Message).new
                guard
              end

              it('aborts') do
                expect { sut.call }.to raise_error(SystemExit, text)
              end
              it('exits 1') { expect(exit_error.status).to eq 1 }
            end

            context 'when the sort of a dom is unknown' do
              let(:words) { %w[dom zoo sort] }
              let(:sort) { Object.new }
              let(:error) { 'no label for zoo' }

              before do
                stub(Commands::Acts::SortCommand).new(words, registry) {
                  sort
                }
                stub(sort).call { raise Dudes::Dom::Unknown, error }
                guard(Commands::Acts::SortCommand)
              end

              it('aborts') do
                expect { sut.call }.to raise_error(SystemExit, error)
              end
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
                  dont_allow(Dudes::Talk::Message).new
                  mock(Terminal).warn(Commands::Usage::TEXT)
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
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).dude_names { %w[lark] }
              mock(Bar).new { bar }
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

            before do
              dont_allow(Bar).new
              guard(Commands::Acts::MessageCommand)
              mock(Commands::Acts::MessageCommand)
                .new(words, registry) { command }
              mock(command).call
            end

            it('sends the words as a message') { sut.call }
          end

          describe 'global word' do
            let(:words) { %w[git] }
            let(:bare) { Object.new }

            before do
              stub(BareCommand).new { bare }
              stub(bare).global_word? { true }
              mock(bare).run_global
              guard
            end

            it('runs the word in the global') { sut.call }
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
                  mock(Commands::Notes::LocalNamed)
                    .new(words, registry) { local }
                  mock(local).call
                  guard
                end

                it("runs the local #{name}") do
                  expect { sut.call }.not_to raise_error
                end
              end
            end

            context 'when another command comes with local after a name' do
              let(:words) { %w[@ walter new local] }
              let(:command) { Object.new }

              before do
                stub(Commands::NewCommand).new(words, registry) {
                  command
                }
                mock(command).call
                guard(Commands::NewCommand)
                dont_allow(Commands::Notes::LocalNamed).new
              end

              it('runs the command') { sut.call }
            end

            context 'when local comes alone' do
              let(:words) { %w[local] }
              let(:command) { Object.new }

              before do
                guard(Commands::Acts::MessageCommand)
                mock(Commands::Acts::MessageCommand)
                  .new(words, registry) { command }
                mock(command).call
                dont_allow(Commands::Notes::LocalNamed).new
              end

              it('runs the message command') { sut.call }
            end
          end

          describe 'set of a key' do
            let(:write) { Object.new }

            context 'when a name comes first' do
              let(:words) { %w[@ walter set role nest] }

              before do
                mock(Commands::Notes::LocalSet).new(words, registry) { write }
                mock(write).call
                guard
              end

              it('sets the key of that name') { sut.call }
            end

            context 'when no name comes' do
              let(:words) { %w[set role nest] }

              before do
                mock(Commands::Notes::LocalSet).new(words, registry) { write }
                mock(write).call
                guard
              end

              it('sets the key of the caller') { sut.call }
            end

            context 'when two names come' do
              let(:words) { %w[@ walter @ wren set role nest] }

              it('is a set') { expect(sut).to be_set }
            end

            context 'when a dom comes before the key' do
              let(:words) { %w[dom xvcd set role nest] }

              it('is not a set') { expect(sut).not_to be_set }
            end
          end
        end
      end
    end
  end
end
