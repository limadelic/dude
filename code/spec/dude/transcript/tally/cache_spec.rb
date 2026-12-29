require_relative '../../../spec_helper'
require 'json'
require_relative '../../../../lib/dude/transcript/tally/cache'

module Dude
  module Transcript
    module Tally
      describe Cache do
        let(:sut) { described_class.new(price_table) }

        let(:price_table) { Object.new }
        let(:usage) { { 'input_tokens' => 100 } }

        let(:window) { '5h' }
        let(:week) { 'week' }
        let(:session) { 'sess-a' }
        let(:start) { 1000 }

        let(:cost) { sut.cost(window, session) }
        let(:seen) { sut.seen?(window, 'msg-1') }

        let(:usage_record) do
          {
            id: 'msg-1', model: 'claude-opus-5', usage: usage,
            epoch: 2000, session: session
          }
        end

        let(:file_path) { '/path/to/transcript.jsonl' }
        let(:file_mtime) { 1234567890 }
        let(:file_offset) { 5000 }
        let(:file_state) { [file_mtime, file_offset] }
        let(:stored) { sut.file_state(file_path) }

        let(:dump) { sut.to_h }
        let(:window_data) { dump[:windows][window] }
        let(:window_start) { sut.window_start(window) }

        let(:back) do
          cache = described_class.new(price_table)
          cache.from_h(JSON.parse(JSON.dump(dump)))
          cache
        end

        before { stub(price_table).cost('claude-opus-5', usage) { 1.5 } }

        describe '#add' do
          before { sut.start_at(window, start) }

          context 'with a new record' do
            before { sut.add(window, usage_record) }

            it('adds its cost to the session') { expect(cost).to eq(1.5) }
            it('marks its id as seen') { expect(seen).to be true }
          end

          context 'when id already seen in window' do
            before do
              sut.add(window, usage_record)
              sut.add(window, usage_record.merge(epoch: 3000))
            end

            it('ignores duplicate id') { expect(cost).to eq(1.5) }
          end

          context 'when epoch is before window start' do
            before { sut.add(window, usage_record.merge(epoch: 500)) }

            it('ignores records before start') { expect(cost).to eq(0) }
          end

          context 'when epoch is at window start' do
            before { sut.add(window, usage_record.merge(epoch: start)) }

            it('counts records at window start') { expect(cost).to eq(1.5) }
          end

          context 'with a window never started' do
            before { sut.add(week, usage_record) }

            it('is not counted') { expect(sut.cost(week, session)).to eq(0) }
          end

          context 'with multiple sessions' do
            let(:usage_b) { { 'input_tokens' => 200 } }
            let(:cost_b) { sut.cost(window, 'sess-b') }
            let(:record_b) do
              usage_record.merge(id: 'msg-2', session: 'sess-b', usage: usage_b)
            end

            before do
              stub(price_table).cost('claude-opus-5', usage_b) { 2.5 }
              sut.add(window, usage_record)
              sut.add(window, record_b)
            end

            it('tracks $ of the first session') { expect(cost).to eq(1.5) }
            it('tracks $ of the second session') { expect(cost_b).to eq(2.5) }
          end

          context 'with multiple records same session' do
            let(:usage_2) { { 'input_tokens' => 200 } }
            let(:record_2) do
              usage_record.merge(id: 'msg-2', epoch: 2500, usage: usage_2)
            end

            before do
              stub(price_table).cost('claude-opus-5', usage_2) { 2.0 }
              sut.add(window, usage_record)
              sut.add(window, record_2)
            end

            it('accumulates $ per session') { expect(cost).to eq(3.5) }
          end
        end

        describe '#start_at' do
          context 'with a new window' do
            before { sut.start_at(window, start) }

            it('sets window start') do
              expect(sut.window_start(window)).to eq(start)
            end
          end

          context 'when start changes' do
            before do
              sut.start_at(window, start)
              sut.add(window, usage_record)
              sut.start_at(window, 2500)
            end

            it('clears cost sums') { expect(cost).to eq(0) }
          end

          context 'when start changes and the id comes again' do
            before do
              sut.start_at(window, start)
              sut.add(window, usage_record)
              sut.start_at(window, 1500)
              sut.add(window, usage_record.merge(epoch: 3000))
            end

            it('clears seen ids') { expect(cost).to eq(1.5) }
          end

          context 'when start changes with file state' do
            before do
              sut.start_at(window, start)
              sut.mark_file(file_path, file_mtime, file_offset)
              sut.start_at(window, 2500)
            end

            it('keeps file offset') { expect(stored).to eq(file_state) }
          end

          context 'when start unchanged' do
            before do
              sut.start_at(window, start)
              sut.add(window, usage_record)
              sut.start_at(window, start)
            end

            it('keeps cost sums') { expect(cost).to eq(1.5) }
          end
        end

        describe '#window_start' do
          let(:infinite) { 1.0 / 0 }

          it('is infinite') { expect(window_start).to eq(infinite) }
        end

        describe '#cost' do
          before { sut.start_at(window, start) }

          it('is 0 for a new session') do
            expect(sut.cost(window, 'sess-x')).to eq(0)
          end
        end

        describe '#seen?' do
          it('is false for an unknown window') { expect(seen).to be false }
        end

        describe '#mark_file' do
          context 'with a file' do
            before { sut.mark_file(file_path, file_mtime, file_offset) }

            it('stores file mtime and offset') do
              expect(stored).to eq(file_state)
            end
          end

          context 'when the file state is set again' do
            let(:newer) { [file_mtime + 100, file_offset + 1000] }

            before do
              sut.mark_file(file_path, file_mtime, file_offset)
              sut.mark_file(file_path, *newer)
            end

            it('updates file state') { expect(stored).to eq(newer) }
          end
        end

        describe '#file_state' do
          it('returns nil for unknown file') { expect(stored).to be_nil }
        end

        describe '#to_h' do
          before do
            sut.start_at(window, start)
            sut.add(window, usage_record)
            sut.mark_file(file_path, file_mtime, file_offset)
          end

          it('dumps files') do
            expect(dump[:files]).to eq(file_path => file_state)
          end
          it('dumps window start') { expect(window_data[:start]).to eq(start) }
          it('dumps the cost') do
            expect(window_data[:costs]).to eq(session => 1.5)
          end
          it('dumps seen ids') do
            expect(window_data[:seen_ids]).to eq(['msg-1'])
          end
          it('dumps the version mark') { expect(dump[:version]).to eq(2) }

          context 'when the dumped files are changed' do
            before { sut.to_h[:files].clear }

            it('keeps file state') { expect(stored).to eq(file_state) }
          end

          context 'when the dumped costs are changed' do
            before { window_data[:costs].clear }

            it('keeps session cost') { expect(cost).to eq(1.5) }
          end

          context 'after a JSON roundtrip' do
            let(:seen_back) { back.seen?(window, 'msg-1') }
            let(:start_back) { back.window_start(window) }

            it('keeps window start') { expect(start_back).to eq(start) }
            it('keeps session cost') do
              expect(back.cost(window, session)).to eq(1.5)
            end
            it('keeps seen id') { expect(seen_back).to be true }
          end

          context 'after a JSON generate and parse roundtrip' do
            let(:file_mtime) { 1234567890.5 }
            let(:json_back) do
              cache = described_class.new(price_table)
              cache.from_h(JSON.parse(JSON.generate(dump)))
              cache
            end
            let(:again) { json_back.tap { |c| c.add(window, usage_record) } }
            let(:file_back) { json_back.file_state(file_path) }
            let(:cost_back) { json_back.cost(window, session) }
            let(:seen_back) { json_back.seen?(window, 'msg-1') }
            let(:cost_again) { again.cost(window, session) }

            it('keeps file state') { expect(file_back).to eq(file_state) }
            it('keeps window cost') { expect(cost_back).to eq(1.5) }
            it('keeps seen id') { expect(seen_back).to be true }
            it('does not count a seen id again') do
              expect(cost_again).to eq(1.5)
            end
          end
        end

        describe '#from_h' do
          let(:json_window) do
            { start: start, costs: { session => 1.5 }, seen_ids: ['msg-1'] }
          end
          let(:hash_data) do
            files = { file_path => file_state }
            windows = { window => json_window }
            JSON.parse(JSON.generate(version: 2, files:, windows:))
          end

          before { sut.from_h(hash_data) }

          it('loads file state') { expect(stored).to eq(file_state) }
          it('loads window start') do
            expect(sut.window_start(window)).to eq(start)
          end
          it('loads window costs') { expect(cost).to eq(1.5) }
          it('loads seen ids') { expect(seen).to be true }

          context 'with empty hash' do
            let(:hash_data) do
              JSON.parse(JSON.generate(version: 2, files: {}, windows: {}))
            end

            it('loads no file state') { expect(stored).to be_nil }
            it('loads no cost') { expect(cost).to eq(0) }
          end

          context 'without the version mark' do
            let(:hash_data) do
              files = { file_path => file_state }
              JSON.parse(JSON.generate(files:, windows: {}))
            end

            it('loads no file state') { expect(stored).to be_nil }
          end
        end

        describe '#session_ids' do
          let(:five) { { costs: { 'walter' => 1, 'donny' => 2 } } }
          let(:seven) { { costs: { 'walter' => 3, 'maude' => 4 } } }
          let(:ids) { sut.session_ids }
          let(:windows) { { '5h' => five, '7d' => seven } }
          let(:text) { JSON.generate(version: 2, files: {}, windows: windows) }

          before { sut.from_h(JSON.parse(text)) }

          it('names each session once') do
            expect(ids).to eq(%w[walter donny maude])
          end
        end

        describe 'multiple windows' do
          let(:week_start) { 500 }
          let(:week_record) { usage_record.merge(epoch: 700) }

          before do
            sut.start_at(window, start)
            sut.start_at(week, week_start)
            sut.add(window, usage_record)
            sut.add(week, week_record)
          end

          let(:week_cost) { sut.cost(week, session) }

          it('counts the first window alone') { expect(cost).to eq(1.5) }
          it('counts each window alone') { expect(week_cost).to eq(1.5) }

          context 'when one window start changes' do
            before { sut.start_at(window, 2500) }

            it('clears the changed window') { expect(cost).to eq(0) }
            it('keeps the other window') { expect(week_cost).to eq(1.5) }
          end
        end
      end
    end
  end
end
