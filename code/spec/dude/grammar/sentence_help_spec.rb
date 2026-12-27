require 'dude/helpers/cli'
require 'dude/grammar/sentence_help'

RSpec.describe Dude::Grammar::SentenceHelp do
  let(:words) do
    text = [
      Dude::Grammar::Sentence.filter_words,
      Dude::Grammar::Sentence.verbs
    ].join(' ')
    text.split - ['NAME']
  end
  let(:commands) { Dude::Helpers::Cli.all_commands.keys }
  let(:missing) do
    Dude::Commands::COMMANDS.words.select { described_class.line(_1).nil? }
  end

  it 'has a line for each word that is no command of its own' do
    expect(described_class::LINES.keys)
      .to match_array(
        words.uniq - commands - Dude::Local::Body.words + %w[todo todos minion]
      )
  end

  it 'gives the usage and the description in one line' do
    expect(described_class.text(%w[help ls]))
      .to eq 'dude ls  # List your dudes'
  end

  it 'gives a line for each word, in order' do
    expect(described_class.text(%w[help ls solos]))
      .to eq "dude ls  # List your dudes\n" \
             'dude solos [COMMAND]  # List the solo dudes'
  end

  it 'gives the usage of a command from Thor' do
    expect(described_class.text(%w[help yolo]))
      .to eq 'dude yolo  # Agent view with no permission prompts'
  end

  it 'gives the line of the guide' do
    expect(described_class.text(%w[help guide]))
      .to eq 'dude guide  # Open the guide of the book'
  end

  it 'gives the usage of a command by its alias' do
    expect(described_class.text(%w[help status_line]))
      .to eq 'dude bar [PIECE] [on|off]  # ' \
             'Print the bar or one piece: brain, usage or models; ' \
             'on and off switch it'
  end

  it('has no line for list') { expect(described_class.line('list')).to be_nil }
  it('no line for list or message') { expect(missing).to eq %w[list message] }

  it 'gives nothing when a word is unknown' do
    expect(described_class.text(%w[help ls gecko])).to be_nil
  end

  it 'leaves the other words alone' do
    expect(described_class.text(%w[help])).to be_nil
    expect(described_class.text(%w[ls help])).to be_nil
  end
end
