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
  let(:budget) { 1_000 }
  let(:written) { [] }

  before do
    stub(Dude::Local::Marker).new(cache) { marker }
    stub(marker).time { Time.parse(merged) }
    stub(marker).write { |time| written << time }
    stub(Dude::Local::Words).new(transcript) { words }
    stub(words).call { list }
  end

  describe '#rows' do
    it 'gives the words after the merged time, oldest first' do
      expect(sut.rows(budget)).to eq([first_row, second_row])
    end

    it 'leaves out a word at exactly the merged time' do
      expect(sut.rows(budget)).not_to include(same[:text])
    end

    context 'when the budget fits one row' do
      let(:budget) { first_row.length + 1 }

      it 'gives only the oldest word that fits' do
        expect(sut.rows(budget)).to eq([first_row])
      end
    end

    context 'when the first new word is over the budget' do
      let(:first) do
        { time: '2035-01-06T09:00:00.000Z', text: 'sale at nune and the tide' }
      end

      it 'gives the first word cut to the budget' do
        expect(sut.rows(31)).to eq(['Jan 6 9:00 AM sale at nune and'])
      end
    end

    context 'when a second word at the same time is over the budget' do
      let(:second) { { time: first[:time], text: 'tidewater at noon' } }
      let(:budget) { first_row.length + 1 + 20 }

      it 'gives the first word, then the second cut to the rest' do
        expect(sut.rows(budget)).to eq([first_row, 'Jan 6 9:00 AM tidew'])
      end
    end

    context 'when the new words fill the budget exactly' do
      let(:budget) { (first_row.length + 1) + (second_row.length + 1) }

      it 'gives both words whole' do
        expect(sut.rows(budget)).to eq([first_row, second_row])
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
        { time: '2035-01-06T09:00:00.000Z', text: 'sale at nune and the tide' }
      end
      let(:budget) { 31 }

      it 'writes the time of the cut word' do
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

    context 'when no row was printed' do
      let(:budget) { 0 }

      it 'writes nothing' do
        sut.mark
        expect(written).to be_empty
      end
    end
  end
end
