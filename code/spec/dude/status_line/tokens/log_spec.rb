require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/tokens/log'
require 'stringio'

module Dude
  module StatusLine
    module Tokens
      describe Log do
        let(:path) { '/h/session.jsonl' }
        let(:text) { +'' }
        let(:sut) { described_class.new(path) }
        let(:state) { sut.advance({}) }
        let(:none) { described_class.new(nil) }
        let(:kept) { { 'offset' => 5 } }
        let(:compact) { line(type: 'system', subtype: 'compact_boundary') }
        let(:filler) { line(type: 'user') * 100_000 }
        let(:whole) { usage(100).bytesize }
        let(:counts) do
          {
            input_tokens: 5,
            cache_read_input_tokens: 60,
            cache_creation_input_tokens: 2
          }
        end
        let(:sums) { line(message: { usage: counts }) }
        let(:next_state) do
          {
            'path' => path,
            'offset' => text.bytesize,
            'tokens' => 40,
            'mark' => 0
          }
        end
        let(:counted) do
          {
            'path' => path,
            'offset' => text.bytesize,
            'tokens' => 10,
            'mark' => nil
          }
        end
        let(:mark_at) { compact.bytesize + usage(40).bytesize }
        let(:stale) do
          { 'path' => path, 'offset' => text.bytesize + 1, 'tokens' => 7 }
        end
        let(:other) do
          { 'path' => '/other.jsonl', 'offset' => 0, 'tokens' => 999 }
        end
        let(:broken) { { 'path' => path, 'offset' => 0, 'tokens' => 'abc' } }
        let(:odd_offset) do
          { 'path' => path, 'offset' => 'abc', 'tokens' => 7 }
        end
        let(:broken_mark) do
          { 'path' => path, 'offset' => 0, 'tokens' => 7, 'mark' => 'abc' }
        end

        def line(hash) = "#{JSON.generate(hash)}\n"

        def usage(tokens, side: false)
          line(isSidechain: side, message: { usage: { input_tokens: tokens } })
        end

        def tokens_of(from = {}) = sut.advance(from)['tokens']

        before do
          stub(Files).file?(path) { true }
          stub(Files).size(path) { text.bytesize }
          stub(Files).open(path, 'rb') do |&block|
            block.call(StringIO.new(text))
          end
        end

        context 'without a log' do
          before { dont_allow(Files).file? }

          it('keeps the state') { expect(none.advance(kept)).to eq(kept) }
        end

        context 'with requests in the log' do
          before { text << usage(100) << usage(200) }

          it('takes the tokens of the first request') do
            expect(tokens_of).to eq(100)
          end

          it('reads to the end') do
            expect(state['offset']).to eq(text.bytesize)
          end

          context 'with input, cache read and cache creation tokens' do
            before { text.replace(sums) }

            it('sums the three token counts') { expect(tokens_of).to eq(67) }
          end
        end

        context 'with a sidechain request first' do
          before { text << usage(900, side: true) << usage(200) }

          it('takes the main chain request') { expect(tokens_of).to eq(200) }
        end

        context 'with a compact in the log' do
          before { text << usage(100) << compact << usage(20) << usage(30) }

          it('takes the request after a compact') do
            expect(tokens_of).to eq(20)
          end
        end

        context 'with two compacts in the log' do
          before do
            text << usage(100) << compact << usage(20) << compact << usage(30)
          end

          it('takes the request after the last compact') do
            expect(tokens_of).to eq(30)
          end
        end

        context 'with a compact and no request after it' do
          before { text << usage(100) << compact }

          it('has no tokens') { expect(tokens_of).to be_nil }
        end

        context 'with a partial compact at the end' do
          before { text << usage(100) << '{"subtype":"compact_boundary"' }

          it('has no tokens') { expect(tokens_of).to be_nil }
        end

        context 'with a compact far back in a big log' do
          before { text << usage(55) << compact << filler << usage(77) }

          let(:head) { usage(55).bytesize }

          it('finds the compact in the chunks') do
            expect(state['mark']).to eq(head)
          end

          it('takes the request after it') { expect(tokens_of).to eq(77) }
        end

        context 'with an incomplete last line' do
          before { text << usage(100) << usage(200).chomp }

          it('stops at the whole line') { expect(state['offset']).to eq(whole) }

          context 'when the line is completed' do
            before do
              state
              text << "\n"
            end

            it('reads the line') do
              expect(sut.advance(state)['tokens']).to eq(100)
            end
          end
        end

        context 'with a state past the first request' do
          before { text << usage(10) << usage(40) }

          let(:mid) { { 'path' => path, 'offset' => usage(10).bytesize } }

          it('reads from the offset') do
            expect(sut.advance(mid)['tokens']).to eq(40)
          end
        end

        context 'with a non-ASCII line' do
          before do
            text << usage(10)
            state
          end

          before { text << line(note: 'é') << usage(40) }

          it('counts the bytes') { expect(sut.advance(state)).to eq(counted) }
        end

        context 'with a second tick' do
          before do
            text << compact << usage(40)
            state
          end

          context 'when bytes are appended' do
            before { text << usage(999) }

            it('reads the new bytes') do
              expect(sut.advance(state)).to eq(next_state)
            end
          end

          context 'when a line before the offset changes' do
            before { text.replace(compact + usage(20)) }

            it('keeps the tokens') { expect(tokens_of(state)).to eq(40) }
          end

          context 'when a compact is appended' do
            before { text << compact << usage(15) }

            it('takes a new compact') { expect(tokens_of(state)).to eq(15) }

            it('moves the mark') do
              expect(sut.advance(state)['mark']).to eq(mark_at)
            end
          end
        end

        context 'with no request yet' do
          before do
            text << compact
            state
          end

          context 'when a request is appended' do
            before do
              text << usage(20)
              mock(Files).open(path, 'rb') do |&block|
                block.call(StringIO.new(text))
              end
            end

            it('takes it from the new bytes') do
              expect(tokens_of(state)).to eq(20)
            end
          end
        end

        context 'with a log that became shorter' do
          before { text << usage(50) }

          it('scans the log again') { expect(tokens_of(stale)).to eq(50) }
        end

        context 'with no request in the log' do
          before { text << line(type: 'user') }

          it('has no tokens') { expect(tokens_of).to be_nil }
        end

        context 'with a line that names usage and has no message' do
          before { text << line(note: 'usage') }

          it('has no tokens') { expect(tokens_of).to be_nil }
        end

        context 'with a message that has no usage' do
          before { text << line(message: { role: 'user' }, note: 'usage') }

          it('has no tokens') { expect(tokens_of).to be_nil }
        end

        context 'with a broken line that names usage' do
          before { text << "{\"usage\"\n" << usage(200) }

          it('skips the broken line') { expect(tokens_of).to eq(200) }
        end

        context 'with a zero token line' do
          before { text << usage(0) << usage(200) }

          it('skips the line with no tokens') { expect(tokens_of).to eq(200) }
        end

        context 'with a state of another file' do
          before { text << usage(100) }

          it('scans the log again') { expect(tokens_of(other)).to eq(100) }
        end

        context 'with a broken token count in the state' do
          before { text << usage(100) }

          it('scans the log again') { expect(tokens_of(broken)).to eq(100) }
        end

        context 'with a broken offset in the state' do
          before { text << usage(100) }

          it('scans the log again') { expect(tokens_of(odd_offset)).to eq(100) }
        end

        context 'with a broken mark in the state' do
          before { text << usage(100) }

          it('has no mark') do
            expect(sut.advance(broken_mark)['mark']).to be_nil
          end
        end

        context 'with a missing file' do
          before { mock(Files).file?(path) { false } }

          it('keeps the state') { expect(sut.advance({})).to eq({}) }
        end
      end
    end
  end
end
