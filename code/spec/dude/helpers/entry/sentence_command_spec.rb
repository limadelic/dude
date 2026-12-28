require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/entry/sentence_command'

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
  module Helpers
    module Entry
      describe SentenceCommand do
        table = {
          'on' => commands.commands['on'],
          'off' => commands.commands['off'],
          'sort' => commands.commands['sort'],
          'eli' => commands.commands['eli'],
          '-rm' => commands.commands['-rm'],
          'rm' => commands.commands['rm'],
          'color' => commands.commands['color'],
          'mv' => commands.commands['mv'],
          'timeout' => commands.commands['timeout'],
          'new' => commands.commands['new'],
          'list' => commands.commands['list'],
          'message' => commands.commands['message'],
          'role' => commands.commands['role'],
          'gig' => commands.commands['gig'],
          'plan' => commands.commands['plan'],
          'cat' => commands.commands['cat'],
          'minion' => commands.commands['minion'],
          'riley' => commands.commands['riley'],
          'todo' => commands.commands['todo'],
          'todos' => commands.commands['todos'],
          'rules' => commands.commands['rules'],
          'plans' => commands.commands['plans'],
          'cards' => commands.commands['cards'],
          'locals' => commands.commands['locals']
        }

        let(:routes) { table }
        let(:sut) { described_class.new(words, registry) }
        let(:registry) { Object.new }
        let(:actions) { commands.commands }

        before do
          stub(terminal).warn
          stub(terminal).exit { |status| raise SystemExit.new(status) }
          stub(terminal).abort { |message| raise SystemExit.new(1, message) }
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
            stub(commands.commands['list']).new(words, registry) do
              list
            end
            mock(list).call
            guard(commands.commands['list'])
            dont_allow(Notes).local_named
            dont_allow(terminal).warn
          end

          it('calls the list command') { sut.call }
          it('prints nothing') { sut.call }
        end

        describe 'dom cards' do
          let(:words) { %w[dom walter cards] }
          let(:cards) { Object.new }

          before do
            mock(Dom).cards('walter', registry) { cards }
            mock(cards).call
            guard
          end

          it('prints the cards of the dom') { sut.call }
        end

        describe 'dom cards taken away' do
          let(:words) { %w[-dom walter cards] }
          let(:command) { Object.new }
          let(:section) { commands.commands['cards'] }

          before do
            dont_allow(Dom).cards
            stub(section).new(words, registry) { command }
            mock(command).call
            guard(section)
          end

          it('is not the cards of the dom') { sut.call }
        end

        describe 'routes' do
          let(:command) { Object.new }
          let(:keys) { routes.keys }

          before { dont_allow(Notes).local_named }

          it('pins every command word') do
            expect(keys).to match_array(actions.words)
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
          let(:text) { usage.text }

          context 'when the sentence is dude otter rm' do
            let(:words) { %w[@ otter rm] }
            let(:command) { Object.new }

            before do
              stub(commands.commands['rm']).new(words, registry) do
                command
              end
              mock(command).call
              guard(commands.commands['rm'])
            end

            it('calls the command') { sut.call }
          end

          context 'when on comes with no name' do
            let(:words) { %w[on] }
            let(:command) { Object.new }
            let(:on_command) { commands.commands['on'] }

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
                dont_allow(Dudes).message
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
              dont_allow(Dudes).message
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
              stub(actions['sort']).new(words, registry) { sort }
              stub(sort).call { raise Dom.unknown, error }
              guard(actions['sort'])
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
                dont_allow(Dudes).message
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
            stub(Selection).new(words, registry) { selection }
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
          let(:message) { commands.commands['message'] }

          before do
            dont_allow(Bar).new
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
                mock(Notes).local_named(words, registry) { local }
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
              stub(commands.commands['new']).new(words, registry) { command }
              mock(command).call
              guard(commands.commands['new'])
              dont_allow(Notes).local_named
            end

            it('runs the command') { sut.call }
          end

          context 'when local comes alone' do
            let(:words) { %w[local] }
            let(:command) { Object.new }
            let(:message) { commands.commands['message'] }

            before do
              guard(message)
              mock(message).new(words, registry) { command }
              mock(command).call
              dont_allow(Notes).local_named
            end

            it('runs the message command') { sut.call }
          end
        end

        describe 'edit of a key' do
          let(:write) { Object.new }

          context 'when a name comes first' do
            let(:words) { %w[@ walter edit role nest] }

            before do
              mock(Notes).local_edit(words, registry) { write }
              mock(write).call
              guard
            end

            it('edits the key of that name') { sut.call }
          end

          context 'when no name comes' do
            let(:words) { %w[edit role nest] }

            before do
              mock(Notes).local_edit(words, registry) { write }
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
    end
  end
end
