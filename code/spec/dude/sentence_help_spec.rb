require 'dude/helpers/cli'
require 'dude/sentence_help'

RSpec.describe Dude::SentenceHelp do
  let(:words) do
    text = [Dude::Sentence.filter_words, Dude::Sentence.command_words].join(' ')
    text.split - ['NAME']
  end
  let(:commands) { Dude::Helpers::Cli.all_commands.keys }

  it 'has a line for each word that is no command of its own' do
    expect(described_class::LINES.keys).to match_array(words.uniq - commands)
  end

  it 'gives the usage and one line' do
    expect(described_class.text(%w[help ls]))
      .to eq "Usage:\n  dude ls [FILTERS]\n\nList the dudes under their doms"
  end

  it 'leaves the other words alone' do
    expect(described_class.text(%w[help])).to be_nil
    expect(described_class.text(%w[help yolo])).to be_nil
    expect(described_class.text(%w[ls help])).to be_nil
  end
end
