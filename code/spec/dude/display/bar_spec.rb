require_relative '../../spec_helper'
require 'dude/display/bar'
require_relative '../../examples/shared'
require_relative '../../examples/fresh_usage_cache'

describe Dude::Display::Bar do
  include RR::DSL

  let(:state) { Object.new }
  let(:switch) { Object.new }
  let(:pieces) { Object.new }
  let(:show) { Object.new }
  let(:sut) do
    described_class.new(
      state: state, switch: switch, pieces: pieces, show: show
    )
  end
  let(:unknown) { raise_error(SystemExit, 'no piece named nope') }
  let(:usage) do
    "Usage: dude bar [on|off|PIECE|PIECE on|off|sort [PIECE...]]\n" \
      'pieces: brain pomo usage models account'
  end

  before { stub(state).names { %w[context models] } }

  it 'prints the usage for three words' do
    expect { sut.run(%w[models on off]) }.to raise_error(SystemExit, usage)
  end

  it 'prints the usage for three words with a bad one' do
    expect { sut.run(%w[nope on off]) }.to raise_error(SystemExit, usage)
  end

  it 'names a bad word after a switch' do
    expect { sut.run(%w[on nope]) }.to unknown
  end

  it('names a bad word') { expect { sut.run(%w[nope]) }.to unknown }

  it 'names a bad word after a piece' do
    expect { sut.run(%w[brain nope]) }.to unknown
  end

  context 'with a word for each part' do
    before do
      stub(show).run([]) { :bar }
      stub(show).run(%w[context]) { :brain }
      stub(switch).on { :on }
      stub(switch).off { :off }
      stub(pieces).set('context', 'off') { :set }
      stub(pieces).sort(%w[models context]) { :sorted }
      stub(pieces).sort([]) { :listed }
    end

    it('shows the bar') { expect(sut.run([])).to eq :bar }
    it('shows a piece') { expect(sut.run(%w[brain])).to eq :brain }
    it('goes on') { expect(sut.run(%w[on])).to eq :on }
    it('goes off') { expect(sut.run(%w[off])).to eq :off }
    it('sets a piece') { expect(sut.run(%w[brain off])).to eq :set }
    it('sorts') { expect(sut.run(%w[sort models brain])).to eq :sorted }
    it('sorts no names') { expect(sut.run(%w[sort])).to eq :listed }
  end
end

describe Dude::Display::BarShow do
  include RR::DSL
  include_context 'made-up home'

  let(:sut) { described_class.new }
  let(:runner) { Object.new }
  let(:saved) do
    { 'input' => '{}', 'window' => 'win', 'log' => 'log', 'models' => 'mod' }
  end

  before do
    stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { 'sid' }
    stub(Dude::StatusLine::BarSnapshot).read('sid') { saved }
  end

  it 'draws a piece from the saved window, log and models of the session' do
    mock(Dude::StatusLine::Runner).new('{}', window: 'win', log: 'log', models: 'mod') { runner }
    stub(runner).draw(['context']) { 'BAR' }

    expect { sut.run(['context']) }.to output("BAR\n").to_stdout
  end

  context 'in a plain shell with a saved bar of dude and of lark' do
    before do
      stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { nil }
      stub(Dude::Helpers::Targets).new { Object.new.tap { |t| stub(t).call { [Struct.new(:id).new('dude-sid')] } } }
      stub(Dude::StatusLine::BarSnapshot).read('dude-sid') { saved }
      dont_allow(Dude::StatusLine::BarSnapshot).read('lark-sid')
    end

    it 'prints the bar of dude and not of another dude' do
      mock(Dude::StatusLine::Runner).new('{}', window: 'win', log: 'log', models: 'mod') { runner }
      stub(runner).draw(['context']) { 'BAR' }

      expect { sut.run(['context']) }.to output("BAR\n").to_stdout
    end
  end

  it 'draws a piece by its own word when the piece is off' do
    Dude::Display::BarState.new.set('context', false)
    mock(Dude::StatusLine::Runner).new('{}', window: 'win', log: 'log', models: 'mod') { runner }
    stub(runner).draw(['context']) { 'BAR' }

    expect { sut.run(['context']) }.to output("BAR\n").to_stdout
  end

  it 'runs the piped status line when the pipe sends its input' do
    json = '{"session_id":"sid"}'
    stub(IO).select { [$stdin] }
    stub($stdin).tty? { false }
    stub($stdin).read { json }
    mock(Dude::StatusLine::Runner).new(json) { runner }
    stub(runner).run

    sut.run([])
  end

  it 'draws the enabled pieces when the open pipe sends nothing' do
    state = Object.new
    stub(Dude::Display::BarState).new { state }
    stub(state).enabled { ['context'] }
    stub(IO).select { nil }
    stub($stdin).tty? { false }
    mock(Dude::StatusLine::Runner).new('{}', window: 'win', log: 'log', models: 'mod') { runner }
    stub(runner).draw(['context']) { 'BAR' }

    expect { sut.run([]) }.to output("BAR\n").to_stdout
  end

  context 'without a session id' do
    let(:targets) { Object.new }

    before do
      stub(ENV).[]('CLAUDE_CODE_SESSION_ID') { nil }
      stub(targets).call { [] }
    end

    it 'finds the dude without taking a removed one over' do
      mock(Dude::Helpers::Targets).new(Dude::Grammar::DefaultName::TARGET, anything, takeover: false) { targets }
      dont_allow(Dude::Dudes::Aside).takeover
      stub(Dude::StatusLine::BarSnapshot).read(nil) { nil }

      expect { sut.run(['context']) }
        .to raise_error(SystemExit, 'no bar yet for dude')
    end

    it 'reads the bar of the dude and of no other session' do
      dude = Struct.new(:id).new('dude-sid')
      stub(Dude::Helpers::Targets).new { targets }
      stub(targets).call { [dude] }
      mock(Dude::StatusLine::BarSnapshot).read('dude-sid') { nil }

      expect { sut.run(['context']) }
        .to raise_error(SystemExit, 'no bar yet for dude')
    end
  end

  context 'with a session id and no bar' do
    before { stub(Dude::StatusLine::BarSnapshot).read('sid') { nil } }

    it 'says no bar yet for this session' do
      expect { sut.run(['context']) }
        .to raise_error(SystemExit, 'no bar yet for this session')
    end
  end

  context 'under DUDE_NO_KEYCHAIN with a saved bar' do
    around do |example|
      ENV['DUDE_NO_KEYCHAIN'] = '1'
      example.run
    ensure
      ENV.delete('DUDE_NO_KEYCHAIN')
    end

    before { dont_allow(Dude::StatusLine::Spend::AnthropicToken).fetch }

    it 'prints nothing to show for usage and asks no token' do
      expect { sut.run(['usage']) }
        .to output("nothing to show for usage\n").to_stdout
    end
  end
end

describe Dude::Display::BarShow, 'the bar of a status line run' do
  include RR::DSL
  include_context 'made-up home'
  include_context 'fresh usage cache'

  let(:window) { { 'used_percentage' => 30 } }
  let(:json) { { 'session_id' => 'sid', 'context_window' => window }.to_json }

  around do |example|
    original = ENV.fetch('CLAUDE_CODE_SESSION_ID', nil)
    ENV['CLAUDE_CODE_SESSION_ID'] = 'sid'
    example.run
  ensure
    ENV['CLAUDE_CODE_SESSION_ID'] = original
  end

  def run_status_line
    out = $stdout = StringIO.new
    Dude::StatusLine::Runner.new(json).run
    out.string
  ensure
    $stdout = STDOUT
  end

  it 'prints the same text as the status line that saved it' do
    stub(Dude::StatusLine::Spend::AnthropicToken).fetch { '' }
    stub(Dude::StatusLine::StatusFile).save(anything, anything)
    stub(IO).select { nil }
    stub($stdin).tty? { false }
    line = run_status_line

    expect(line).to include('🧠')
    expect { Dude::Display::BarShow.new.run([]) }.to output(line).to_stdout
  end
end
