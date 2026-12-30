require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/bar/line/runner'

module Dude
  module Interface
    describe Bar::Line::Runner do
      let(:bars) { Object.new }
      let(:bar) { Object.new }
      let(:sections) { Object.new }
      let(:builder) { Object.new }
      let(:context) { Object.new }
      let(:requests) { Object.new }
      let(:account) { Object.new }
      let(:saved) { nil }
      let(:input) { { 'context_window' => { 'used_percentage' => 10 } } }
      let(:sut) do
        described_class.new(
          input.to_json, bars: bars, bar: bar, sections: sections
        )
      end

      before do
        stub(bars).read { saved }
        stub(bars).save { nil }
        stub(bar).enabled { %w[context sun moon models] }
        stub(sections).new(input, 10, 30, {}) { builder }
        stub(builder).build { %w[🧠 🎭] }
        stub(Bar::Line::Tokens::Base).new { context }
        stub(context).tick { 30 }
        stub(context).peek { 10 }
        stub(context).state { {} }
        stub(Usage::Requests).new { requests }
        stub(requests).counts { {} }
        stub(requests).tick { {} }
        stub(requests).state { {} }
        stub(Claude::Account).new(input) { account }
        stub(account).subscription? { true }
      end

      context 'with the pieces on' do
        before { mock(Terminal).puts('🧠 🎭') }

        it('joins the pieces with a space') { sut.run }

        it('ticks the context') { sut.run }
      end

      context 'when the bar is drawn without a tick' do
        before { mock(sections).new(input, 10, 10, {}) { builder } }

        it('peeks the context') { expect(sut.draw(%w[context])).to eq('🧠 🎭') }
      end

      context 'when no piece is on' do
        before do
          stub(bar).enabled { [] }
          stub(builder).build([]) { [] }
          mock(Terminal).puts('')
        end

        it('draws an empty line') { sut.run }
      end

      context 'when the json is empty' do
        let(:sut) do
          described_class.new('{}', bars: bars, bar: bar, sections: sections)
        end

        before do
          stub(sections).new({}, 0, 30, {}) { builder }
          stub(Claude::Account).new({}) { account }
          mock(Terminal).puts('🧠 🎭')
        end

        it('draws an empty session') { sut.run }
      end

      context 'when the json does not parse' do
        let(:sut) do
          described_class.new(
            'not json', bars: bars, bar: bar, sections: sections
          )
        end
        let(:warning) do
          "Error parsing JSON: unexpected token 'not' at line 1 column 1"
        end

        before do
          stub(sections).new({}, 0, 30, {}) { builder }
          stub(Claude::Account).new({}) { account }
          mock(Terminal).puts('🧠 🎭')
          mock(Terminal).warn(warning)
        end

        it('draws the bar with no session') { sut.run }

        it('warns the error') { sut.run }
      end

      context 'with a window in the env' do
        let(:input) do
          {
            'context_window' => {
              'used_percentage' => 20, 'total_input_tokens' => 100_000
            }
          }
        end

        before do
          stub(Env).[]('CLAUDE_CODE_AUTO_COMPACT_WINDOW') { '250000' }
          stub(sections).new(input, 59, 30, {}) { builder }
          mock(Terminal).puts('🧠 🎭')
        end

        it('sizes the context by the window') { sut.run }
      end

      context 'with a 9% used percentage' do
        let(:input) { { 'context_window' => { 'used_percentage' => 9 } } }

        before do
          mock(sections).new(input, 9, 30, {}) { builder }
          mock(Terminal).puts('🧠 🎭')
        end

        it('draws the 9% context') { sut.run }
      end

      context 'when a piece fails' do
        before do
          stub(builder).build { raise 'boom' }
          mock(Terminal).warn('Error: boom')
          mock(Terminal).puts('🧠 [ERROR: RuntimeError]')
        end

        it('rescues any standard error') do
          expect { sut.run }.not_to raise_error
        end

        it('shows the error on the bar line') { sut.run }

        it('warns the error') { sut.run }
      end

      context 'when the account is subscribed with models' do
        before do
          mock(requests).tick { {} }
          mock(Terminal).puts('🧠 🎭')
        end

        it('ticks the requests') { sut.run }
      end

      context 'when the bar has no models' do
        before do
          stub(bar).enabled { %w[context sun moon] }
          dont_allow(requests).tick
          mock(Terminal).puts('🧠 🎭')
        end

        it('counts without a tick') { sut.run }
      end

      context 'when the bar is drawn with models' do
        before do
          mock(sections).new(input, 10, 10, {}) { builder }
          dont_allow(requests).tick
        end

        it('counts the requests without a tick') do
          expect(sut.draw(%w[context sun moon models])).to eq('🧠 🎭')
        end
      end

      context 'when the account is not subscribed' do
        before do
          stub(account).subscription? { false }
          dont_allow(requests).tick
          mock(Terminal).puts('🧠 🎭')
        end

        it('counts without a tick') { sut.run }
      end

      context 'with a saved log for the session' do
        let(:input) do
          {
            'session_id' => 'sid',
            'context_window' => { 'used_percentage' => 10 }
          }
        end

        before do
          stub(bars).read('sid') { { 'log' => { 'tokens' => 5 } } }
          mock(Bar::Line::Tokens::Base).new(
            input, anything, { 'tokens' => 5 }
          ) { context }
          mock(Terminal).puts('🧠 🎭')
        end

        it('draws the saved context') { sut.run }
      end

      context 'when the saved state is not a hash' do
        let(:saved) { ['log'] }

        before { mock(Terminal).puts('🧠 🎭') }

        it('ignores the saved state') { sut.run }
      end

      context 'with a log given to the runner' do
        let(:sut) do
          described_class.new(
            input.to_json, bars: bars, bar: bar, sections: sections,
            log: { 'tokens' => 1 }
          )
        end
        let(:saved) { { 'log' => { 'tokens' => 5 } } }

        before do
          mock(Bar::Line::Tokens::Base).new(
            input, anything, { 'tokens' => 1 }
          ) { context }
          mock(Terminal).puts('🧠 🎭')
        end

        it('prefers the log given') { sut.run }
      end

      context 'with the models saved for the session' do
        let(:saved) { { 'models' => { 'x' => 1 } } }

        before do
          mock(Usage::Requests).new(input, { 'x' => 1 }) { requests }
          mock(Terminal).puts('🧠 🎭')
        end

        it('starts with the saved models') { sut.run }
      end

      context 'with models given to the runner' do
        let(:sut) do
          described_class.new(
            input.to_json, bars: bars, bar: bar, sections: sections,
            models: { 'y' => 2 }
          )
        end
        let(:saved) { { 'models' => { 'x' => 1 } } }

        before do
          mock(Usage::Requests).new(input, { 'y' => 2 }) { requests }
          mock(Terminal).puts('🧠 🎭')
        end

        it('prefers the models given') { sut.run }
      end

      context 'when the default Snapshot is stubbed to read and save nil' do
        let(:sut) do
          described_class.new(input.to_json, bar: bar, sections: sections)
        end

        before do
          stub(Bar::Snapshot).read { nil }
          stub(Bar::Snapshot).save { nil }
          mock(Terminal).puts('🧠 🎭')
        end

        it('draws the line with no snapshot') { sut.run }
      end

      context 'when the state is stubbed to enable sun and moon' do
        let(:sut) do
          described_class.new(input.to_json, bars: bars, sections: sections)
        end

        before do
          stub(Bar::State).new { bar }
          stub(bar).enabled { %w[sun moon] }
          mock(builder).build(%w[sun moon]) { %w[🧠 🎭] }
          mock(Terminal).puts('🧠 🎭')
        end

        it('builds the pieces it enables') { sut.run }
      end

      context 'when the default SectionBuilder is stubbed to builder' do
        let(:sut) do
          described_class.new(input.to_json, bars: bars, bar: bar)
        end

        before do
          stub(Bar::Line::SectionBuilder).new { builder }
          mock(Terminal).puts('🧠 🎭')
        end

        it('draws the line with that builder') { sut.run }
      end
    end
  end
end

module Dude
  module Interface
    describe Bar::Line::Runner, 'context build' do
      let(:input) { { 'context_window' => { 'used_percentage' => 10 } } }
      let(:bars) { Object.new }
      let(:bar) { Object.new }
      let(:sections) { Object.new }
      let(:builder) { Object.new }
      let(:context) { Object.new }
      let(:sut) do
        described_class.new(
          input.to_json, bars: bars, bar: bar, sections: sections
        )
      end

      before do
        stub(bars).read { nil }
        stub(bars).save { nil }
        stub(bar).enabled { %w[context] }
        stub(sections).new { builder }
        stub(builder).build { %w[🧠 🎭] }
        stub(context).tick { 30 }
        stub(context).state { {} }
        mock(Bar::Line::Tokens::Base).new(input, anything, nil) { context }
        mock(Terminal).puts('🧠 🎭')
      end

      it('builds the context once') { sut.run }
    end
  end
end
