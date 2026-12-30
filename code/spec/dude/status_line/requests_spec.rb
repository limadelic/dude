require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/requests'

module Dude
  module StatusLine
    describe Requests do
      let(:path) { '/log/session.jsonl' }
      let(:session) { { 'transcript_path' => path } }
      let(:counter) { Object.new }
      let(:drawn) { { 'files' => {}, 'counts' => { 'opus' => 2 } } }
      let(:later) { { 'files' => {}, 'counts' => { 'opus' => 3 } } }
      let(:requests) { described_class.new(session) }

      context 'on the first tick' do
        let(:want) { { 'opus' => 2 } }

        before do
          stub(Usage::Log::RequestCounter).new.with_no_args { counter }
          mock(counter).advance(path, {}) { drawn }
        end

        it('counts the whole log') { expect(requests.tick).to eq(want) }
      end

      context 'on the next tick' do
        let(:want) { { 'opus' => 3 } }

        before do
          stub(Usage::Log::RequestCounter).new.with_no_args { counter }
          mock(counter).advance(path, {}) { drawn }
          mock(counter).advance(path, drawn) { later }
          requests.tick
        end

        it('counts only the new requests') { expect(requests.tick).to eq(want) }
      end

      context 'with the state of a tick' do
        let(:want) { { 'opus' => 2 } }
        let(:kept) { described_class.new(session, requests.state) }

        before do
          stub(Usage::Log::RequestCounter).new.with_no_args { counter }
          mock(counter).advance(path, {}) { drawn }
          requests.tick
        end

        it('keeps the state for the next draw') do
          expect(kept.counts).to eq(want)
        end
      end

      context 'with a saved state' do
        let(:want) { { 'haiku' => 3 } }
        let(:kept) { described_class.new(session, saved) }
        let(:saved) { { 'counts' => want } }

        before { dont_allow(Usage::Log::RequestCounter).new }

        it('shows saved counts, reads no log') do
          expect(kept.counts).to eq(want)
        end
      end

      context 'without a saved state' do
        let(:none) { described_class.new(session, nil) }

        it('shows no counts without state') { expect(none.counts).to eq({}) }
      end

      context 'without a transcript path' do
        let(:bare) { described_class.new({}) }
        let(:nothing) { { 'files' => {}, 'counts' => {} } }

        before do
          stub(Usage::Log::RequestCounter).new.with_no_args { counter }
          mock(counter).advance(nil, {}) { nothing }
        end

        it('counts nothing without a path') { expect(bare.tick).to eq({}) }
      end
    end
  end
end
