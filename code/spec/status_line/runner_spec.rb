require_relative '../spec_helper'
require_relative '../../lib/dude/status_line/runner'

describe Dude::StatusLine::Runner do
  include RR::DSL

  let(:line) { "🧠 🎭\n" }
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
    described_class.new(input.to_json, bars: bars, bar: bar, sections: sections)
  end
  let(:printed) { screen_of { sut.run } }

  before do
    stub(bars).read { saved }
    stub(bars).save { nil }
    stub(bar).enabled { %w[context usage models] }
    stub(sections).new(input, 10, 30, {}) { builder }
    stub(builder).build { %w[🧠 🎭] }
    stub(Dude::StatusLine::Brain::Tokens::Base).new { context }
    stub(context).tick { 30 }
    stub(context).peek { 10 }
    stub(context).state { {} }
    stub(Dude::StatusLine::Requests).new { requests }
    stub(requests).counts { {} }
    stub(requests).tick { {} }
    stub(requests).state { {} }
    stub(Dude::StatusLine::Account).new(input) { account }
    stub(account).subscription? { true }
  end

  it('joins the pieces with a space') { expect(printed).to eq(line) }

  it('ticks the context') { expect(printed).to end_with(line) }

  context 'when the bar is drawn without a tick' do
    before { mock(sections).new(input, 10, 10, {}) { builder } }

    it('peeks the context') { expect(sut.draw(%w[context])).to eq('🧠 🎭') }
  end

  context 'when no piece is on' do
    before do
      stub(bar).enabled { [] }
      stub(builder).build([]) { [] }
    end

    it('draws an empty line') { expect(printed).to eq("\n") }
  end

  context 'when the json is empty' do
    let(:sut) do
      described_class.new('{}', bars: bars, bar: bar, sections: sections)
    end

    before do
      stub(sections).new({}, 0, 30, {}) { builder }
      stub(Dude::StatusLine::Account).new({}) { account }
    end

    it('draws an empty session') { expect(printed).to end_with(line) }
  end

  context 'when the json does not parse' do
    let(:sut) do
      described_class.new('not json', bars: bars, bar: bar, sections: sections)
    end

    before do
      stub(sections).new({}, 0, 30, {}) { builder }
      stub(Dude::StatusLine::Account).new({}) { account }
    end

    it('draws the bar with no session') do
      expect { sut.run }.to output(line).to_stdout
    end

    let(:warning) do
      "Error parsing JSON: unexpected token 'not' at line 1 column 1\n"
    end

    it('warns the error') { expect { sut.run }.to output(warning).to_stderr }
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
      key = Dude::StatusLine::Brain::Tokens::Percentage::WINDOW
      stub(ENV).[](key) { '250000' }
      stub(sections).new(input, 59, 30, {}) { builder }
    end

    it('sizes the context by the window') { expect(printed).to end_with(line) }
  end

  context 'with a 9% used percentage' do
    let(:input) { { 'context_window' => { 'used_percentage' => 9 } } }

    before { mock(sections).new(input, 9, 30, {}) { builder } }

    it('draws the 9% context') { expect(printed).to end_with(line) }
  end

  context 'when a piece fails' do
    before { stub(builder).build { raise 'boom' } }

    let(:error) { "🧠 [ERROR: RuntimeError]\n" }
    let(:warning) { "Error: boom\n" }

    it('rescues any standard error') { expect { sut.run }.not_to raise_error }

    it('shows the error on the bar line') do
      expect { sut.run }.to output(error).to_stdout
    end

    it('warns the error') { expect { sut.run }.to output(warning).to_stderr }
  end

  context 'when the account is subscribed with models' do
    before { mock(requests).tick { {} } }

    it('ticks the requests') { expect(printed).to end_with(line) }
  end

  context 'when the bar has no models' do
    before do
      stub(bar).enabled { %w[context usage] }
      dont_allow(requests).tick
    end

    it('counts without a tick') { expect(printed).to end_with(line) }
  end

  context 'when the bar is drawn with models' do
    before do
      mock(sections).new(input, 10, 10, {}) { builder }
      dont_allow(requests).tick
    end

    it('counts the requests without a tick') do
      expect(sut.draw(%w[context usage models])).to eq('🧠 🎭')
    end
  end

  context 'when the account is not subscribed' do
    before do
      stub(account).subscription? { false }
      dont_allow(requests).tick
    end

    it('counts without a tick') { expect(printed).to end_with(line) }
  end

  context 'with a saved log for the session' do
    let(:input) do
      { 'session_id' => 'sid', 'context_window' => { 'used_percentage' => 10 } }
    end

    before do
      stub(bars).read('sid') { { 'log' => { 'tokens' => 5 } } }
      mock(Dude::StatusLine::Brain::Tokens::Base).new(
        input, anything, { 'tokens' => 5 }
      ) { context }
    end

    it('draws the saved context') { expect(printed).to end_with(line) }
  end

  context 'when the saved state is not a hash' do
    let(:saved) { ['log'] }

    it('ignores the saved state') { expect(printed).to end_with(line) }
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
      mock(Dude::StatusLine::Brain::Tokens::Base).new(
        input, anything, { 'tokens' => 1 }
      ) { context }
    end

    it('prefers the log given') { expect(printed).to end_with(line) }
  end

  context 'with the models saved for the session' do
    let(:saved) { { 'models' => { 'x' => 1 } } }

    before do
      mock(Dude::StatusLine::Requests).new(input, { 'x' => 1 }) { requests }
    end

    it('starts with the saved models') { expect(printed).to end_with(line) }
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
      mock(Dude::StatusLine::Requests).new(input, { 'y' => 2 }) { requests }
    end

    it('prefers the models given') { expect(printed).to end_with(line) }
  end

  context 'when the default BarSnapshot is stubbed to read and save nil' do
    let(:sut) do
      described_class.new(input.to_json, bar: bar, sections: sections)
    end

    before do
      stub(Dude::StatusLine::BarSnapshot).read { nil }
      stub(Dude::StatusLine::BarSnapshot).save { nil }
    end

    it('draws the line with no snapshot') { expect(printed).to end_with(line) }
  end

  context 'when the default Display::Bar::State is stubbed to enable usage' do
    let(:sut) do
      described_class.new(input.to_json, bars: bars, sections: sections)
    end

    before do
      stub(Dude::Display::Bar::State).new { bar }
      stub(bar).enabled { %w[usage] }
      mock(builder).build(%w[usage]) { %w[🧠 🎭] }
    end

    it('builds the pieces it enables') { expect(printed).to end_with(line) }
  end

  context 'when the default SectionBuilder is stubbed to builder' do
    let(:sut) do
      described_class.new(input.to_json, bars: bars, bar: bar)
    end

    before { stub(Dude::StatusLine::SectionBuilder).new { builder } }

    it('draws the line with that builder') { expect(printed).to end_with(line) }
  end
end

describe Dude::StatusLine::Runner, 'context build' do
  include RR::DSL

  let(:line) { "🧠 🎭\n" }
  let(:input) { { 'context_window' => { 'used_percentage' => 10 } } }
  let(:bars) { Object.new }
  let(:bar) { Object.new }
  let(:sections) { Object.new }
  let(:builder) { Object.new }
  let(:context) { Object.new }
  let(:sut) do
    described_class.new(input.to_json, bars: bars, bar: bar, sections: sections)
  end
  let(:printed) { screen_of { sut.run } }

  before do
    stub(bars).read { nil }
    stub(bars).save { nil }
    stub(bar).enabled { %w[context] }
    stub(sections).new { builder }
    stub(builder).build { %w[🧠 🎭] }
    stub(context).tick { 30 }
    stub(context).state { {} }
    mock(Dude::StatusLine::Brain::Tokens::Base).new(
      input, anything, nil
    ) { context }
  end

  it('builds the context once') { expect(printed).to end_with(line) }
end
