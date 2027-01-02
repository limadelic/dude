require 'dude/interface/cli'
require 'dude/interface/grammar/sentence_help'

module Dude
  module Interface
    module Grammar
      describe SentenceHelp do
        let(:words) do
          Commands::COMMANDS.words + Sentence::FILTERS.keys +
            Filters::SETS.words
        end
        let(:missing) { words.select { described_class.line(_1).nil? } }
        let(:act) { described_class.text(%w[help message]) }
        let(:app) { Object.new.extend(described_class) }
        let(:no_super) { /no superclass method 'start'/ }
        let(:yolo_line) { 'dude yolo  # Agent view with no permission prompts' }
        let(:solos_line) { 'dude solos [COMMAND]  # List the solo dudes' }
        let(:two_lines) { "#{yolo_line}\n#{solos_line}" }
        let(:guide_line) { 'dude guide  # Open the guide of the book' }
        let(:bar_line) do
          'dude bar [PIECE...] [on|off]  # ' \
          'Print the bar or pieces: brain, pomo, sun, moon, models, account; ' \
          'on and off switch it'
        end
        let(:trans_line) { 'dude transcript  # Manage transcripts' }
        let(:local_line) do
          'dude local [SECTION]  # Print the local or one section'
        end
        let(:recap_line) do
          'dude recap  # Before a compact, save what you typed in ' \
      'the local (dude hooks on runs it)'
        end
        let(:home_line) do
          'dude home_file PATH  # Print a home file for the hook'
        end
        let(:rules_line) { 'dude [NAME] rules  # Print the rules of a dude' }
        let(:cards_line) { 'dude [NAME] cards  # Print the cards of a dude' }
        let(:timeout_line) do
          'dude [NAME] timeout [MINUTES]  # Show or set the time ' \
      'limit of a minion'
        end
        let(:rows) { described_class.book_rows }
        let(:yolo_row) do
          ['dude yolo', '# Agent view with no permission prompts']
        end
        let(:doms_row) { ['dude doms', '# List doms: emoji, name, row count'] }
        let(:message_line) { 'dude NAME TEXT  # Send words to a dude' }

        it 'gives the usage and the description in one line' do
          expect(described_class.text(%w[help solos])).to eq solos_line
        end

        it 'gives a line for each word, in order' do
          expect(described_class.text(%w[help yolo solos])).to eq two_lines
        end

        it 'gives the usage of a command from Thor' do
          expect(described_class.text(%w[help yolo])).to eq yolo_line
        end

        it 'gives the line of the guide' do
          expect(described_class.text(%w[help guide])).to eq guide_line
        end

        it 'gives the usage of a command by its alias' do
          expect(described_class.text(%w[help status_line])).to eq bar_line
        end

        it 'gives the line of transcript' do
          expect(described_class.text(%w[help transcript])).to eq trans_line
        end

        it 'gives the line of recap' do
          expect(described_class.text(%w[help recap])).to eq recap_line
        end

        it 'gives the line of a command with an underscore' do
          expect(described_class.text(%w[help home_file])).to eq home_line
        end

        it 'gives the line of timeout' do
          expect(described_class.line('timeout')).to eq timeout_line
        end

        it('gives the line of message') { expect(act).to eq message_line }

        it 'gives the line of a section word of the local' do
          expect(described_class.line('rules')).to eq rules_line
        end

        it 'gives the line of another section word of the local' do
          expect(described_class.text(%w[help cards])).to eq cards_line
        end

        context 'with the help word' do
          before { mock(Terminal).puts(yolo_line) }

          it('prints the line of help') { app.start(%w[help yolo]) }
        end

        it 'goes on to the next start' do
          expect { app.start(%w[ls]) }.to raise_error(NoMethodError, no_super)
        end

        it('has no line for list') do
          expect(described_class.line('list')).to be_nil
        end
        it('no line for these only') do
          expect(missing).to eq %w[list @]
        end
        it('has no old line') do
          expect(SentenceHelp::LINES.keys - words).to eq []
        end

        it 'gives nothing when a word is unknown' do
          expect(described_class.text(%w[help ls gecko])).to be_nil
        end

        it 'gives nothing for help without a word' do
          expect(described_class.text(%w[help])).to be_nil
        end

        it 'gives nothing when help is not the first word' do
          expect(described_class.text(%w[ls help])).to be_nil
        end

        it('has a row for each book word') do
          expect(rows.size).to eq SentenceHelp::BOOK.size
        end
        it('starts the book rows with yolo') do
          expect(rows.first).to eq yolo_row
        end
        it('ends with recap') { expect(rows.last.first).to eq 'dude recap' }
        it('takes yolo as a book row') do
          expect(described_class.book?(yolo_row)).to be(true)
        end
        it('leaves out doms') do
          expect(described_class.book?(doms_row)).to be(false)
        end
        let(:form) { described_class.line('local') }

        it('gives the form of local with a key') do
          expect(form).to eq local_line
        end
      end
    end
  end
end
