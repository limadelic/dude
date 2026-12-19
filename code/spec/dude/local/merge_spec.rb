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

    context 'when there is no transcript' do
      let(:transcript) { nil }

      before { dont_allow(Dude::Local::Words).new }

      it 'gives no rows' do
        expect(sut.rows(budget)).to eq([])
      end
    end
  end

  describe '#fresh_times' do
    it 'gives the times of the words after the merged time' do
      expect(sut.fresh_times).to eq(
        [Time.parse(first[:time]), Time.parse(second[:time])]
      )
    end
  end

  describe '#mark' do
    before { sut.rows(budget) }

    it 'writes the time of the newest printed word' do
      sut.mark
      expect(written).to eq([Time.parse(second[:time])])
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
