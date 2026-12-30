require_relative '../spec_helper'
require_relative '../../lib/dude/commands'

module Dude
  describe Commands do
    describe '.paths' do
      let(:paths) { described_class.paths(%w[cat ideas]) }

      it 'keeps the built-in command over a section with its word' do
        expect(paths['cat']).to eq('helpers/notes/cat_command')
      end

      it 'maps a section word to SectionCommand' do
        expect(paths['ideas']).to eq(Commands::SECTION)
      end
    end

    subject(:names) do
      Commands::COMMANDS.words.to_h do |word|
        [word, Commands::COMMANDS[word].name]
      end
    end

    it 'maps on to OnCommand' do
      expect(names['on']).to eq('Dude::Helpers::Power::OnCommand')
    end

    it 'maps off to OffCommand' do
      expect(names['off']).to eq('Dude::Helpers::Power::OffCommand')
    end

    it 'maps sort to SortCommand' do
      expect(names['sort']).to eq('Dude::Helpers::Acts::SortCommand')
    end

    it 'maps eli to Command' do
      expect(names['eli']).to eq('Dude::Helpers::Notes::Eli::Command')
    end

    it 'maps -rm to RestoreCommand' do
      expect(names['-rm']).to eq('Dude::Helpers::Power::RestoreCommand')
    end

    it 'maps rm to RmCommand' do
      expect(names['rm']).to eq('Dude::Helpers::Power::RmCommand')
    end

    it 'maps color to ColorCommand' do
      expect(names['color']).to eq('Dude::Helpers::Acts::ColorCommand')
    end

    it 'maps mv to MoveCommand' do
      expect(names['mv']).to eq('Dude::Helpers::Acts::MoveCommand')
    end

    it 'maps timeout to TimeoutCommand' do
      expect(names['timeout']).to eq('Dude::Helpers::Acts::TimeoutCommand')
    end

    it 'maps new to NewCommand' do
      expect(names['new']).to eq('Dude::Helpers::NewCommand')
    end

    it 'maps list to ShowCommand' do
      expect(names['list']).to eq('Dude::Helpers::Views::ShowCommand')
    end

    it 'maps message to MessageCommand' do
      expect(names['message']).to eq('Dude::Helpers::Acts::MessageCommand')
    end

    let(:minion) { 'Dude::Interface::Grammar::Entry::MinionSentence' }

    it 'maps minion to MinionSentence' do
      expect(names['minion']).to eq(minion)
    end
  end
end
