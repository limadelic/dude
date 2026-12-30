require_relative '../../spec_helper'
require_relative '../../../lib/dude/interface/commands'

module Dude
  module Interface
    describe Commands do
      describe '.paths' do
        let(:paths) { described_class.paths(%w[cat ideas]) }

        it 'keeps the built-in command over a section with its word' do
          expect(paths['cat']).to eq('interface/commands/notes/cat_command')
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

      let(:on) { 'Dude::Interface::Commands::Power::OnCommand' }
      let(:off) { 'Dude::Interface::Commands::Power::OffCommand' }

      it('maps on to OnCommand') { expect(names['on']).to eq(on) }

      it('maps off to OffCommand') { expect(names['off']).to eq(off) }

      let(:sort) { 'Dude::Interface::Commands::Acts::SortCommand' }

      it('maps sort to SortCommand') { expect(names['sort']).to eq(sort) }

      let(:eli) { 'Dude::Interface::Commands::Notes::Eli::Command' }

      it 'maps eli to Command' do
        expect(names['eli']).to eq(eli)
      end

      let(:restore) { 'Dude::Interface::Commands::Power::RestoreCommand' }

      it('maps -rm to RestoreCommand') { expect(names['-rm']).to eq(restore) }

      it 'maps rm to RmCommand' do
        expect(names['rm']).to eq('Dude::Interface::Commands::Power::RmCommand')
      end

      let(:color) { 'Dude::Interface::Commands::Acts::ColorCommand' }
      let(:move) { 'Dude::Interface::Commands::Acts::MoveCommand' }
      let(:timeout) { 'Dude::Interface::Commands::Acts::TimeoutCommand' }

      it('maps color to ColorCommand') { expect(names['color']).to eq(color) }

      it('maps mv to MoveCommand') { expect(names['mv']).to eq(move) }

      it('maps timeout to TimeoutCommand') do
        expect(names['timeout']).to eq(timeout)
      end

      it 'maps new to NewCommand' do
        expect(names['new']).to eq('Dude::Interface::Commands::NewCommand')
      end

      let(:show) { 'Dude::Interface::Commands::Views::ShowCommand' }

      it('maps list to ShowCommand') { expect(names['list']).to eq(show) }

      let(:message) { 'Dude::Interface::Commands::Acts::MessageCommand' }

      it 'maps message to MessageCommand' do
        expect(names['message']).to eq(message)
      end

      let(:minion) { 'Dude::Interface::Grammar::Entry::MinionSentence' }

      it 'maps minion to MinionSentence' do
        expect(names['minion']).to eq(minion)
      end
    end
  end
end
