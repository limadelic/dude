require_relative '../../../../../spec_helper'
require 'dude/interface/bar/line/runner'

module Dude
  module Interface
    describe Bar::Line::Runner, 'models' do
      let(:session) do
        {
          'session_id' => 'sid', 'context_window' => {}, 'rate_limits' => {},
          'model' => { 'id' => 'claude-opus-5' },
          'transcript_path' => '/fixture/sid.jsonl'
        }
      end
      let(:json) { session.to_json }
      let(:saved) { nil }
      let(:given) { nil }
      let(:models) { nil }
      let(:state) { {} }
      let(:counts) { {} }
      let(:ticked) { { 'opus' => 2 } }
      let(:bars) { Object.new }
      let(:bar) { Object.new }
      let(:sections) { Object.new }
      let(:builder) { Object.new }
      let(:requests) { Object.new }
      let(:account) { Object.new }
      let(:context) { Object.new }
      let(:percentage) { Object.new }
      let(:sut) do
        described_class.new(
          json, window: nil, models: models,
          bars: bars, bar: bar, sections: sections
        )
      end

      before do
        stub(bars).read(session['session_id']) { saved }
        stub(bars).save { nil }
        stub(bar).enabled { %w[models] }
        stub(Bar::Line::Tokens::Percentage).new(session, nil) { percentage }
        stub(percentage).value { 10 }
        stub(Bar::Line::Tokens::Base).new(session, percentage, nil) { context }
        stub(context).tick { 30 }
        stub(context).peek { 10 }
        stub(context).state { {} }
        stub(Usage::Requests).new(session, given) { requests }
        stub(requests).counts { counts }
        stub(requests).tick { ticked }
        stub(requests).state { state }
        stub(Claude::Account).new(session) { account }
        stub(account).subscription? { true }
        stub(sections).new { builder }
        stub(builder).build { ['🎭'] }
      end

      context 'with no saved models' do
        before { mock(sections).new(session, 10, 10, {}) { builder } }

        it('gives the sections no counts before the first tick') do
          expect(sut.draw(%w[models])).to eq('🎭')
        end
      end

      context 'with a saved models state' do
        let(:saved) { { 'models' => { 'counts' => { 'opus' => 3 } } } }
        let(:given) { saved['models'] }
        let(:counts) { { 'opus' => 3 } }

        before do
          dont_allow(requests).tick
          mock(sections).new(session, 10, 10, counts) { builder }
        end

        it('gives the sections the saved counts with no tick') do
          expect(sut.draw(%w[models])).to eq('🎭')
        end
      end

      context 'with a saved models state and a models argument' do
        let(:saved) { { 'models' => { 'counts' => { 'opus' => 3 } } } }
        let(:models) { { 'counts' => { 'opus' => 5 } } }
        let(:given) { models }
        let(:counts) { { 'opus' => 5 } }

        before { mock(sections).new(session, 10, 10, counts) { builder } }

        it(
          'gives the sections the models argument counts, not the saved ones'
        ) do
          expect(sut.draw(%w[models])).to eq('🎭')
        end
      end

      context 'with another session id' do
        let(:session) { super().merge('session_id' => 'other') }
        let(:saved) { { 'models' => { 'counts' => { 'opus' => 7 } } } }
        let(:given) { saved['models'] }
        let(:counts) { { 'opus' => 7 } }

        before { mock(sections).new(session, 10, 10, counts) { builder } }

        it('gives the sections the counts saved under its session id') do
          expect(sut.draw(%w[models])).to eq('🎭')
        end
      end

      context 'with a saved state that is a list' do
        let(:saved) { [] }

        before { mock(sections).new(session, 10, 10, {}) { builder } }

        it('gives the sections no counts from a saved list') do
          expect(sut.draw(%w[models])).to eq('🎭')
        end
      end

      context 'with the models argument left out' do
        let(:saved) { { 'models' => { 'counts' => { 'opus' => 3 } } } }
        let(:given) { saved['models'] }
        let(:counts) { { 'opus' => 3 } }
        let(:sut) do
          described_class.new(
            json, window: nil, bars: bars, bar: bar, sections: sections
          )
        end

        before { mock(sections).new(session, 10, 10, counts) { builder } }

        it('gives the sections the saved counts without a models argument') do
          expect(sut.draw(%w[models])).to eq('🎭')
        end
      end

      context 'with the bars argument left out' do
        let(:saved) { { 'models' => { 'counts' => { 'opus' => 3 } } } }
        let(:given) { saved['models'] }
        let(:counts) { { 'opus' => 3 } }
        let(:sut) do
          described_class.new(json, window: nil, bar: bar, sections: sections)
        end

        before do
          stub(Bar::Snapshot).read('sid') { saved }
          mock(sections).new(session, 10, 10, counts) { builder }
        end

        it('gives the sections the counts of the bar snapshot') do
          expect(sut.draw(%w[models])).to eq('🎭')
        end
      end

      context 'on a subscription' do
        before { mock(sections).new(session, 10, 30, ticked) { builder } }

        it('gives the sections the ticked counts on a subscription') do
          expect(sut.draw(%w[models], tick: true)).to eq('🎭')
        end
      end

      context 'on an enterprise account' do
        before do
          stub(account).subscription? { false }
          dont_allow(requests).tick
          mock(sections).new(session, 10, 30, counts) { builder }
        end

        it('gives the sections the counts with no tick on enterprise') do
          expect(sut.draw(%w[models], tick: true)).to eq('🎭')
        end
      end

      context 'with the models piece off' do
        before do
          dont_allow(requests).tick
          mock(sections).new(session, 10, 30, counts) { builder }
        end

        it('gives the sections no counts with the models piece off') do
          expect(sut.draw(%w[context], tick: true)).to eq('🎭')
        end
      end

      context 'when the bar runs' do
        let(:state) { { 'counts' => { 'opus' => 1 } } }

        before do
          mock(bars).save(session, json, nil, {}, models: state)
          mock(Terminal).puts('🎭')
        end

        it('saves the models state of the tick') { sut.run }
      end

      context 'when the bar runs with the models piece off' do
        let(:state) { { 'files' => {}, 'counts' => { 'opus' => 3 } } }
        let(:saved) { { 'models' => state } }
        let(:given) { state }

        before do
          stub(bar).enabled { %w[context] }
          mock(bars).save(session, json, nil, {}, models: state)
          mock(Terminal).puts('🎭')
        end

        it('keeps the saved models state when the models piece is off') do
          sut.run
        end
      end
    end
  end
end
