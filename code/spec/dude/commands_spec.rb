require_relative '../spec_helper'
require_relative '../../lib/dude/commands'

describe Dude::Commands do
  let(:table) { Dude::Commands::COMMANDS }

  describe '.paths' do
    it 'keeps the built-in command over a section with its word' do
      expect(described_class.paths(['cat'])['cat'])
        .to eq('helpers/notes/cat_command')
    end

    it 'maps a section word to SectionCommand' do
      expect(described_class.paths(['ideas'])['ideas'])
        .to eq(Dude::Commands::SECTION)
    end
  end

  it 'maps on to OnCommand' do
    expect(table['on']).to eq(Dude::Helpers::Power::OnCommand)
  end

  it 'maps off to OffCommand' do
    expect(table['off']).to eq(Dude::Helpers::Power::OffCommand)
  end

  it 'maps sort to SortCommand' do
    expect(table['sort']).to eq(Dude::Helpers::Acts::SortCommand)
  end

  it 'maps eli to EliCommand' do
    expect(table['eli']).to eq(Dude::Helpers::Notes::EliCommand)
  end

  it 'maps -rm to RestoreCommand' do
    expect(table['-rm']).to eq(Dude::Helpers::Power::RestoreCommand)
  end

  it 'maps rm to RmCommand' do
    expect(table['rm']).to eq(Dude::Helpers::Power::RmCommand)
  end

  it 'maps color to ColorCommand' do
    expect(table['color']).to eq(Dude::Helpers::Acts::ColorCommand)
  end

  it 'maps mv to MoveCommand' do
    expect(table['mv']).to eq(Dude::Helpers::Acts::MoveCommand)
  end

  it 'maps new to NewCommand' do
    expect(table['new']).to eq(Dude::Helpers::NewCommand)
  end

  it 'maps list to ShowCommand' do
    expect(table['list']).to eq(Dude::Helpers::Views::ShowCommand)
  end

  it 'maps message to MessageCommand' do
    expect(table['message']).to eq(Dude::Helpers::Acts::MessageCommand)
  end

  it 'maps minion to MinionSentence' do
    expect(table['minion']).to eq(Dude::Helpers::Entry::MinionSentence)
  end
end
