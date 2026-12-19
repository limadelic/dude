require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/merge'

describe Dude::Local::Merge do
  include RR::DSL

  around do |example|
    saved = ENV.fetch('TZ', nil)
    ENV['TZ'] = 'UTC'
    example.run
    ENV['TZ'] = saved
  end

  let(:sut) { described_class.new(transcript) }
  let(:transcript) { '/zorb/session.jsonl' }
  let(:cache) { '/zorb/session.clean.json' }
  let(:marker) { Object.new }
  let(:words) { Object.new }
  let(:merged) { '2035-01-05T12:00:00.000Z' }
  let(:same) { { time: merged, text: 'paint the boat', source: 'typed' } }
  let(:first) { { time: '2035-01-06T09:00:00.000Z', text: 'sale at nune' } }
  let(:second) { { time: '2035-01-07T10:30:00.000Z', text: 'tide at noon' } }
  let(:list) { [same, first, second] }
  let(:first_row) { 'Jan 6 9:00 AM sale at nune' }
  let(:second_row) { 'Jan 7 10:30 AM tide at noon' }
  let(:notice) do
    "cut: read the rest in /zorb/session.jsonl, at #{first[:time]}"
  end
  let(:notice_cost) { notice.length + 1 }
  let(:long_text) { 'sale at nune and the tide ' * 5 }
  let(:cut_row) { 'Jan 6 9:00 AM sale at nune and' }
  let(:tidew_row) { 'Jan 6 9:00 AM tidew' }
  let(:budget) { 1_000 }
  let(:written) { [] }

  before do
    stub(Dude::Local::Marker).new(cache) { marker }
    stub(marker).time { Time.parse(merged) }
    stub(marker).write { |time| written << time }
    stub(Dude::Local::Words).new(transcript) { words }
    stub(words).call { list }
  end

  def total(rows)
    rows.sum { |row| Dude::Local::Size.of(row) + 1 }
  end

  describe '#rows' do
    it 'gives the words after the merged time, oldest first' do
      expect(sut.rows(budget)).to eq([first_row, second_row])
    end

    context 'when a word has a paste' do
      let(:first) do
        {
          time: '2035-01-06T09:00:00.000Z',
          text: 'sale <pasted_content>x</pasted_content> at nune'
        }
      end
      let(:first_row) do
        'Jan 6 9:00 AM sale <pasted_content>x</pasted_content> at nune'
      end

      it 'gives the paste raw' do
        expect(sut.rows(budget)).to eq([first_row, second_row])
      end
    end

    it 'leaves out a word at exactly the merged time' do
      expect(sut.rows(budget)).not_to include(same[:text])
    end

    context 'when the budget fits one row' do
      let(:budget) { first_row.length + 1 }

      it 'gives only the oldest word that fits, with no line' do
        expect(sut.rows(budget)).to eq([first_row])
      end
    end

    context 'when the first new word is over the budget' do
      let(:first) do
        { time: '2035-01-06T09:00:00.000Z', text: long_text }
      end
      let(:budget) { cut_row.length + 1 + notice_cost }

      it 'gives the first word cut to the budget, then the line' do
        expect(sut.rows(budget)).to eq([cut_row, notice])
      end

      it 'keeps the rows inside the budget' do
        expect(total(sut.rows(budget))).to be <= budget
      end
    end

    context 'when the cut word has an emoji at the cut' do
      let(:first) do
        { time: '2035-01-06T09:00:00.000Z', text: "ab🎈cd#{'e' * 100}" }
      end
      let(:budget) { 18 + notice_cost }

      it 'gives the text before the emoji, then the line' do
        expect(sut.rows(budget)).to eq(['Jan 6 9:00 AM ab', notice])
      end

      it 'keeps the rows inside the budget' do
        expect(total(sut.rows(budget))).to be <= budget
      end
    end

    context 'when the cut group has a second word with a raw time of its own' do
      let(:first) { { time: '2035-01-06T09:00:00Z', text: 'sale at nune' } }
      let(:second) do
        { time: '2035-01-06T09:00:00.000Z', text: 'tidewater at noon ' * 5 }
      end
      let(:notice) do
        "cut: read the rest in /zorb/session.jsonl, at #{second[:time]}"
      end
      let(:budget) { first_row.length + 1 + 20 + notice_cost }

      it 'gives the first, the cut second, and the line to it' do
        expect(sut.rows(budget)).to eq([first_row, tidew_row, notice])
      end
    end

    context 'when the new words fill the budget exactly' do
      let(:budget) { (first_row.length + 1) + (second_row.length + 1) }

      it 'gives both words whole, with no line' do
        expect(sut.rows(budget)).to eq([first_row, second_row])
      end
    end

    context 'when the budget holds the line but no text of the first word' do
      let(:first) do
        { time: '2035-01-06T09:00:00.000Z', text: long_text }
      end
      let(:budget) { notice_cost + 15 }

      it 'gives no rows' do
        expect(sut.rows(budget)).to eq([])
      end
    end

    context 'when there is no transcript' do
      let(:transcript) { nil }

      before { dont_allow(Dude::Local::Words).new }

      it 'gives no rows' do
        expect(sut.rows(budget)).to eq([])
      end
    end
  end

  describe '#given?' do
    let(:ask) { Object.new }
    let(:ask_time) { Time.parse(first[:time]) }
    let(:ask_text) { first[:text] }

    before do
      stub(ask).time { ask_time }
      stub(ask).text { ask_text }
      sut.rows(budget)
    end

    it 'is true for an ask at the time of a printed word' do
      expect(sut.given?(ask)).to be(true)
    end

    context 'when the word was not printed' do
      let(:budget) { first_row.length + 1 }
      let(:ask_time) { Time.parse(second[:time]) }
      let(:ask_text) { second[:text] }

      it 'is false' do
        expect(sut.given?(ask)).to be(false)
      end
    end

    context 'when no row was printed' do
      let(:budget) { 0 }

      it 'is false' do
        expect(sut.given?(ask)).to be(false)
      end
    end

    context 'when a queued word was typed again soon after' do
      let(:first) do
        {
          time: '2035-01-06T09:00:00.000Z', text: 'sale at nune',
          source: 'queued'
        }
      end
      let(:ask_time) { Time.parse('2035-01-06T09:00:30.000Z') }

      it 'is true for the typed twin' do
        expect(sut.given?(ask)).to be(true)
      end
    end

    context 'when the same text came at a clearly other time' do
      let(:first) do
        {
          time: '2035-01-06T09:00:00.000Z', text: 'sale at nune',
          source: 'queued'
        }
      end
      let(:ask_time) { Time.parse('2035-01-06T09:10:00.000Z') }

      it 'is false' do
        expect(sut.given?(ask)).to be(false)
      end
    end
  end

  describe '#mark' do
    before { sut.rows(budget) }

    it 'writes the time of the newest printed word' do
      sut.mark
      expect(written).to eq([Time.parse(second[:time])])
    end

    context 'when the first new word is over the budget' do
      let(:first) do
        { time: '2035-01-06T09:00:00.000Z', text: long_text }
      end
      let(:budget) { cut_row.length + 1 + notice_cost }

      it 'writes the time of the cut group' do
        sut.mark
        expect(written).to eq([Time.parse(first[:time])])
      end
    end

    context 'when the budget cuts the newest word' do
      let(:budget) { first_row.length + 1 }

      it 'writes the time of the last word that was printed' do
        sut.mark
        expect(written).to eq([Time.parse(first[:time])])
      end
    end

    context 'when the budget is too small for the line and some text' do
      let(:first) do
        { time: '2035-01-06T09:00:00.000Z', text: long_text }
      end
      let(:budget) { notice_cost + 15 }

      it 'writes nothing' do
        sut.mark
        expect(written).to be_empty
      end
    end

    context 'when no row was printed' do
      let(:budget) { 0 }

      it 'writes nothing' do
        sut.mark
        expect(written).to be_empty
      end
    end
  end
end
