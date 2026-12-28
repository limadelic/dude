require_relative '../spec_helper'
require_relative '../../lib/dude/commands'

module Dude
  module Commands
    describe Commands do
      let(:table) { COMMANDS }

      describe '.paths' do
        let(:paths) { described_class.paths(%w[cat ideas]) }

        it 'keeps the built-in command over a section with its word' do
          expect(paths['cat']).to eq('helpers/notes/cat_command')
        end

        it 'maps a section word to SectionCommand' do
          expect(paths['ideas']).to eq(SECTION)
        end
      end

      it 'maps on to OnCommand' do
        expect(table['on'].name).to eq('Dude::Helpers::Power::OnCommand')
      end

      it 'maps off to OffCommand' do
        expect(table['off'].name).to eq('Dude::Helpers::Power::OffCommand')
      end

      it 'maps sort to SortCommand' do
        expect(table['sort'].name).to eq('Dude::Helpers::Acts::SortCommand')
      end

      it 'maps eli to Command' do
        expect(table['eli'].name).to eq('Dude::Helpers::Notes::Eli::Command')
      end

      it 'maps -rm to RestoreCommand' do
        expect(table['-rm'].name).to eq('Dude::Helpers::Power::RestoreCommand')
      end

      it 'maps rm to RmCommand' do
        expect(table['rm'].name).to eq('Dude::Helpers::Power::RmCommand')
      end

      it 'maps color to ColorCommand' do
        expect(table['color'].name).to eq('Dude::Helpers::Acts::ColorCommand')
      end

      it 'maps mv to MoveCommand' do
        expect(table['mv'].name).to eq('Dude::Helpers::Acts::MoveCommand')
      end

      let(:timeout) { table['timeout'].name }

      it 'maps timeout to TimeoutCommand' do
        expect(timeout).to eq('Dude::Helpers::Acts::TimeoutCommand')
      end

      it 'maps new to NewCommand' do
        expect(table['new'].name).to eq('Dude::Helpers::NewCommand')
      end

      it 'maps list to ShowCommand' do
        expect(table['list'].name).to eq('Dude::Helpers::Views::ShowCommand')
      end

      let(:message) { table['message'].name }

      it 'maps message to MessageCommand' do
        expect(message).to eq('Dude::Helpers::Acts::MessageCommand')
      end

      let(:minion) { table['minion'].name }

      it 'maps minion to MinionSentence' do
        expect(minion).to eq('Dude::Helpers::Entry::MinionSentence')
      end
    end
  end
end
