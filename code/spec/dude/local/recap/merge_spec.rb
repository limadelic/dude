require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/merge'

describe Dude::Local::Recap::Merge do
  include RR::DSL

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
  let(:first_row) { "- sale at nune\n" }
  let(:second_row) { "- tide at noon\n" }
  let(:written) { [] }

  before do
    stub(Dude::Local::Recap::Marker).new(cache) { marker }
    stub(marker).time { Time.parse(merged) }
    stub(marker).write { |time| written << time }
    stub(Dude::Local::Recap::Words).new(transcript) { words }
    stub(words).call { list }
  end

  describe '#rows' do
    it 'gives every word after the merged time, oldest first, as a list item' do
      expect(sut.rows).to eq([first_row, second_row])
    end

    context 'when a word has a paste' do
      let(:first) do
        {
          time: '2035-01-06T09:00:00.000Z',
          text: 'sale <pasted_content>x</pasted_content> at nune'
        }
      end
      let(:first_row) { "- sale <pasted_content>x</pasted_content> at nune\n" }

      it 'gives the paste raw' do
        expect(sut.rows).to eq([first_row, second_row])
      end
    end

    context 'when a word has more lines' do
      let(:first) do
        { time: '2035-01-06T09:00:00.000Z', text: "sale\n## Rules\n\n- x" }
      end
      let(:first_row) { "- sale\n  ## Rules\n  \n  - x\n" }

      it 'indents each more line by two spaces, under the item' do
        expect(sut.rows).to eq([first_row, second_row])
      end
    end

    it 'leaves out a word at exactly the merged time' do
      expect(sut.rows.join).not_to include(same[:text])
    end

    context 'when there is no transcript' do
      let(:transcript) { nil }

      before { dont_allow(Dude::Local::Recap::Words).new }

      it 'gives no rows' do
        expect(sut.rows).to eq([])
      end
    end
  end

  describe '#mark' do
    it 'writes the time of the newest word' do
      sut.rows
      sut.mark
      expect(written).to eq([Time.parse(second[:time])])
    end

    context 'when no word is new' do
      let(:list) { [same] }

      it 'writes nothing' do
        sut.rows
        sut.mark
        expect(written).to be_empty
      end
    end
  end

  describe '#locked' do
    let(:sut) { described_class.new(transcript, locks) }
    let(:locks) { Object.new }
    let(:lock) { Object.new }
    let(:local) { '/zorb/CLAUDE.local.md' }
    let(:ran) { sut.locked(local) { :ran } }

    before do
      stub(locks).key(local) { '/locks/zorb.lock' }
      stub(locks).new('/locks/zorb.lock') { lock }
      stub(lock).call { |&block| [:held, block.call] }
      dont_allow(marker).time
      dont_allow(words).call
    end

    it 'holds the lock of the local and reads no word before it' do
      expect(ran).to eq(%i[held ran])
    end

    context 'when another session has the same local' do
      let(:transcript) { '/zorb/other.jsonl' }

      it('holds the same lock') { expect(ran).to eq(%i[held ran]) }
    end

    context 'when there is no transcript' do
      let(:transcript) { nil }

      it 'runs the block with no lock' do
        expect(sut.locked('/zorb/CLAUDE.local.md') { :ran }).to eq(:ran)
      end
    end
  end
end
