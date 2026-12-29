require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/merge'

module Dude
  module Local
    module Recap
      describe Merge, '#rows' do
        let(:sut) { described_class.new(transcript) }
        let(:transcript) { '/zorb/session.jsonl' }
        let(:cache) { '/zorb/session.clean.json' }
        let(:marker) { Object.new }
        let(:words) { Object.new }
        let(:merged) { '2035-01-05T12:00:00.000Z' }
        let(:same) { { time: merged, text: 'paint the boat', source: 'typed' } }
        let(:first) do
          { time: '2035-01-06T09:00:00.000Z', text: 'sale at nune' }
        end
        let(:second) do
          { time: '2035-01-07T10:30:00.000Z', text: 'tide at noon' }
        end
        let(:list) { [same, first, second] }
        let(:first_row) { "- sale at nune\n" }
        let(:second_row) { "- tide at noon\n" }

        before do
          stub(Marker).new(cache) { marker }
          stub(Words).new(transcript) { words }
          stub(marker).time { Time.parse(merged) }
          stub(words).call { list }
        end

        it(
          'gives every word after the merged time, oldest first, as a list item'
        ) do
          expect(sut.rows).to eq([first_row, second_row])
        end

        context 'when a word has a paste' do
          let(:first) do
            {
              time: '2035-01-06T09:00:00.000Z',
              text: 'sale <pasted_content>x</pasted_content> at nune'
            }
          end
          let(:first_row) do
            "- sale <pasted_content>x</pasted_content> at nune\n"
          end

          it 'gives the paste raw' do
            expect(sut.rows).to eq([first_row, second_row])
          end
        end

        context 'when a word has more lines' do
          let(:first) do
            {
              time: '2035-01-06T09:00:00.000Z',
              text: "sale\n## Rules\n\n- x"
            }
          end
          let(:first_row) { "- sale\n  ## Rules\n  \n  - x\n" }

          it 'indents each more line by two spaces, under the item' do
            expect(sut.rows).to eq([first_row, second_row])
          end
        end

        it 'leaves out a word at exactly the merged time' do
          expect(sut.rows.join).not_to include(same[:text])
        end

        context 'when the boundary has a time too' do
          before { dont_allow(Boundary).new }

          it 'takes the marker time first' do
            expect(sut.rows).to eq([first_row, second_row])
          end
        end

        context 'when there is no transcript' do
          let(:transcript) { nil }

          before { dont_allow(Words).new }

          it 'gives no rows' do
            expect(sut.rows).to eq([])
          end
        end
      end

      describe Merge do
        let(:sut) { described_class.new(transcript) }
        let(:transcript) { '/zorb/session.jsonl' }
        let(:cache) { '/zorb/session.clean.json' }
        let(:marker) { Object.new }
        let(:words) { Object.new }
        let(:merged) { '2035-01-05T12:00:00.000Z' }
        let(:same) { { time: merged, text: 'paint the boat', source: 'typed' } }
        let(:first) do
          { time: '2035-01-06T09:00:00.000Z', text: 'sale at nune' }
        end
        let(:second) do
          { time: '2035-01-07T10:30:00.000Z', text: 'tide at noon' }
        end
        let(:list) { [same, first, second] }
        let(:first_row) { "- sale at nune\n" }
        let(:second_row) { "- tide at noon\n" }

        before do
          stub(Marker).new(cache) { marker }
          stub(Words).new(transcript) { words }
        end

        describe '#rows when the marker has no time' do
          let(:boundary) { Object.new }
          let(:same_row) { "- paint the boat\n" }

          before do
            stub(marker).time { nil }
            stub(words).call { list }
            stub(Boundary).new(transcript) { boundary }
          end

          context 'when there is a compaction' do
            before { stub(boundary).time { Time.parse(first[:time]) } }

            it 'gives the words after the compaction' do
              expect(sut.rows).to eq([second_row])
            end
          end

          context 'when there is no compaction' do
            before { stub(boundary).time { nil } }

            it 'gives every word' do
              expect(sut.rows).to eq([same_row, first_row, second_row])
            end
          end
        end

        describe '#mark' do
          before do
            stub(marker).time { Time.parse(merged) }
            stub(words).call { list }
          end

          context 'when words are new' do
            before { mock(marker).write(Time.parse(second[:time])) }

            it('writes the time of the newest word') { sut.mark }
          end

          context 'when no word is new' do
            let(:list) { [same] }

            before { dont_allow(marker).write }

            it('writes nothing') { sut.mark }
          end
        end

        describe '#locked' do
          let(:sut) { described_class.new(transcript, locks) }
          let(:locks) { Object.new }
          let(:lock) { Object.new }
          let(:local) { '/zorb/CLAUDE.local.md' }
          let(:saved) { sut.locked(local) { sut.rows } }

          context 'when there is a transcript' do
            before do
              stub(locks).key(local) { '/locks/zorb.lock' }
              stub(locks).new('/locks/zorb.lock') { lock }
              mock(lock).call { |&block| block.call }.ordered
              mock(marker).time { Time.parse(merged) }.ordered
              mock(words).call { list }.ordered
            end

            it 'reads the words only in the lock of the local' do
              expect(saved).to eq([first_row, second_row])
            end

            context 'when another session has the same local' do
              let(:transcript) { '/zorb/other.jsonl' }
              let(:cache) { '/zorb/other.clean.json' }

              it 'holds the same lock' do
                expect(saved).to eq([first_row, second_row])
              end
            end

            context 'when no lock is given' do
              let(:sut) { described_class.new(transcript) }

              before do
                stub(Lock).key(local) { '/locks/zorb.lock' }
                stub(Lock).new('/locks/zorb.lock') { lock }
              end

              it 'takes the Lock class when no lock is given' do
                expect(saved).to eq([first_row, second_row])
              end
            end
          end

          context 'when there is no transcript' do
            let(:transcript) { nil }

            before { dont_allow(locks).new }

            it 'runs the block with no lock' do
              expect(sut.locked(local) { :ran }).to eq(:ran)
            end
          end
        end
      end
    end
  end
end
