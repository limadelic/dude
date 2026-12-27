require_relative '../../../spec_helper'
require 'dude/display/bar'
require 'dude/status_line/runner'

describe Dude::Display::Bar::Show do
  include RR::DSL

  let(:context_window) do
    { 'total_input_tokens' => 124_000, 'total_output_tokens' => 0 }
  end
  let(:json) {
    { 'session_id' => 'sid', 'context_window' => context_window }.to_json
  }
  let(:saved) { {} }
  let(:bars) { Object.new }
  let(:input) { Object.new }
  let(:session) { Object.new }
  let(:state) { Dude::Display::Bar::State.new }
  let(:line) { capture { Dude::StatusLine::Runner.new(json, bars: bars).run } }
  let(:bar) do
    capture do
      described_class.new(
        state, snapshot: bars, input: input, session: session
      ).run([])
    end
  end

  def capture
    out = $stdout = StringIO.new
    yield
    out.string
  ensure
    $stdout = STDOUT
  end

  around do |example|
    original = ENV.fetch('CLAUDE_CODE_AUTO_COMPACT_WINDOW', nil)
    ENV['CLAUDE_CODE_AUTO_COMPACT_WINDOW'] = '200000'
    example.run
  ensure
    ENV['CLAUDE_CODE_AUTO_COMPACT_WINDOW'] = original
  end

  before do
    stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
    stub(Dude::StatusLine::StatusFile).save(anything, anything)
    stub(IO).select { nil }
    stub($stdin).tty? { false }
    stub(bars).save do |_, input_json, window, log, **opts|
      saved.merge!(
        'input' => input_json, 'window' => window,
        'log' => log, 'models' => opts[:models]
      )
    end
    stub(bars).read('sid') { saved }
    stub(input).read { "\n" }
    stub(session).id { 'sid' }
    stub(session).who { 'this session' }
  end

  it('draws the line that the status line drew') { expect(line).to eq(bar) }
end
