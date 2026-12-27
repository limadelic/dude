require_relative '../../spec_helper'
require 'dude/display/bar'
require 'tmpdir'
require_relative '../../examples/shared'
require_relative '../../examples/fresh_usage_cache'

describe Dude::Display::Bar do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:command) { '/opt/tools/dude bar' }
  let(:path) { File.join(@dir, 'settings.json') }
  let(:bar_path) { File.join(@dir, 'dude', 'bar.json') }
  let(:pieces) { Dude::Display::BarState.new(bar_path) }
  let(:record_path) { File.join(@dir, 'dude', 'settings.json') }
  let(:record) { Dude::Settings::SettingsRecord.new(record_path) }
  let(:switch) do
    file = Dude::Settings::SettingsFile.new(path)
    Dude::Display::Bar::Switch.new(
      pieces, command: command, file: file, record: record
    )
  end
  let(:sut) { described_class.new(pieces: pieces, switch: switch) }
  let(:ours) { { 'type' => 'command', 'command' => command, 'padding' => 0 } }

  before { FileUtils.mkdir_p(File.dirname(bar_path)) }

  def settings(data)
    File.write(path, JSON.generate(data))
  end

  def read_settings
    JSON.parse(File.read(path))
  end

  def read_bar
    JSON.parse(File.read(bar_path))
  end

  let(:usage) do
    "Usage: dude bar [on|off|PIECE|PIECE on|off|sort [PIECE...]]\n" \
      'pieces: brain pomo usage models account'
  end

  it 'prints usage and exits 1 for a word that is not a switch or a piece' do
    expect { sut.run(%w[models on off]) }
      .to raise_error(SystemExit, usage)
  end

  it 'prints the piece error and exits 1 for a word that is not a piece' do
    expect { sut.run(%w[nope]) }
      .to raise_error(SystemExit, 'no piece named nope')
  end

  it 'prints the piece error for a word after a piece that is no piece' do
    expect { sut.run(%w[brain nope]) }
      .to raise_error(SystemExit, 'no piece named nope')
  end

  context 'with no word' do
    it 'changes no settings file' do
      allow(Dude::Display::BarShow).to receive(:new)
        .and_return(instance_double(Dude::Display::BarShow, run: nil))
      sut.run([])
      expect(File.exist?(path)).to be(false)
    end
  end

  context 'with sort and no names' do
    before { File.write(bar_path, '{}') }

    it 'lists the bar and each piece in order, with the defaults' do
      expect { sut.run(%w[sort]) }.to output(<<~OUT).to_stdout
        bar off
        brain on
        pomo off
        usage on
        models on
        account off
      OUT
    end

    it 'says bar on with our status line' do
      settings('statusLine' => ours)
      expect { sut.run(%w[sort]) }.to output(/\Abar on\n/).to_stdout
    end

    it 'says bar off with another status line' do
      settings('statusLine' => { 'type' => 'command', 'command' => 'x' })
      expect { sut.run(%w[sort]) }.to output(/\Abar off\n/).to_stdout
    end

    it 'shows the pieces that are off' do
      File.write(bar_path, JSON.generate('pieces' => { 'models' => false }))
      expect { sut.run(%w[sort]) }.to output(/^models off$/).to_stdout
    end

    it 'exits 1 with a settings file that is not valid JSON' do
      File.write(path, '{ "theme": ')
      expect { sut.run(%w[sort]) }
        .to raise_error(SystemExit, 'settings.json is not valid JSON')
    end
  end

  describe 'PIECE on|off' do
    it 'prints the piece off and writes it to bar.json' do
      expect { sut.run(%w[models off]) }.to output("models is off\n").to_stdout
      expect(read_bar).to eq('pieces' => { 'models' => false })
    end

    it 'prints the same line again and changes nothing' do
      sut.run(%w[models off])
      expect { sut.run(%w[models off]) }.to output("models is off\n").to_stdout
      expect(read_bar).to eq('pieces' => { 'models' => false })
    end

    it 'takes the piece back to on and removes the file' do
      sut.run(%w[models off])
      expect { sut.run(%w[models on]) }.to output("models is on\n").to_stdout
      expect(File.exist?(bar_path)).to be(false)
    end

    it 'exits 1 with no change for a name that is no piece' do
      expect { sut.run(%w[nope off]) }
        .to raise_error(SystemExit, 'no piece named nope')
      expect(File.exist?(bar_path)).to be(false)
    end

    it 'exits 1 and changes nothing with a bar.json that is not valid JSON' do
      File.write(bar_path, '{ "pieces":')
      expect { sut.run(%w[models off]) }
        .to raise_error(SystemExit, 'bar.json is not valid JSON')
      expect(File.read(bar_path)).to eq('{ "pieces":')
    end

    it 'changes no bar.json on bar on' do
      sut.run(%w[models off])
      sut.run(['on'])
      expect(read_bar).to eq('pieces' => { 'models' => false })
    end

    it 'changes no settings.json' do
      settings('theme' => 'dark')
      sut.run(%w[models off])
      expect(read_settings).to eq('theme' => 'dark')
    end
  end

  describe 'sort' do
    it 'prints the list with the named pieces first' do
      expect { sut.run(%w[sort models usage]) }.to output(<<~OUT).to_stdout
        bar off
        models on
        usage on
        brain on
        pomo off
        account off
      OUT
    end

    it 'writes the order to bar.json' do
      sut.run(%w[sort models usage])
      expect(read_bar).to eq(
        'order' => %w[models usage context pomo account]
      )
    end

    it 'takes the order out with no names and removes the file' do
      sut.run(%w[sort models])
      sut.run(['sort'])
      expect(File.exist?(bar_path)).to be(false)
    end

    it 'keeps the pieces that are on or off' do
      sut.run(%w[models off])
      sut.run(%w[sort usage])
      expect(read_bar)
        .to eq(
          'pieces' => { 'models' => false },
          'order' => %w[usage context pomo models account]
        )
    end

    it 'exits 1 with no change for a name that is no piece' do
      expect { sut.run(%w[sort nope]) }
        .to raise_error(SystemExit, 'no piece named nope')
      expect(File.exist?(bar_path)).to be(false)
    end

    it 'exits 1 and changes nothing with a bar.json that is not valid JSON' do
      File.write(bar_path, '{ "pieces":')
      expect { sut.run(%w[sort models]) }
        .to raise_error(SystemExit, 'bar.json is not valid JSON')
      expect(File.read(bar_path)).to eq('{ "pieces":')
    end

    it 'makes no file with no names and no file' do
      sut.run(['sort'])
      expect(File.exist?(bar_path)).to be(false)
    end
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
