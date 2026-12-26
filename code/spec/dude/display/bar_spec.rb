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

  let(:bin) { '/opt/tools/dude' }
  let(:command) { '/opt/tools/dude bar' }
  let(:path) { File.join(@dir, 'settings.json') }
  let(:bar_path) { File.join(@dir, 'dude', 'bar.json') }
  let(:pieces) { Dude::Display::BarState.new(bar_path) }
  let(:record_path) { File.join(@dir, 'dude', 'settings.json') }
  let(:record) { Dude::Settings::SettingsRecord.new(record_path) }
  let(:sut) do
    described_class.new(bin: bin, path: path, pieces: pieces, record: record)
  end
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

  context 'with no settings file' do
    it 'makes one with only the status line' do
      expect { sut.run(['on']) }.to output("bar is on\n").to_stdout
      expect(read_settings).to eq('statusLine' => ours)
    end
  end

  context 'with no status line' do
    before { settings('theme' => 'dark', 'env' => { 'A' => '1' }) }

    it 'adds the status line at the end' do
      expect { sut.run(['on']) }.to output("bar is on\n").to_stdout
      expect(read_settings)
        .to eq(
          'theme' => 'dark', 'env' => { 'A' => '1' }, 'statusLine' => ours
        )
    end
  end

  context 'with our status line at another path' do
    before do
      settings(
        'statusLine' => {
          'type' => 'command', 'command' => '/old/dude status_line',
          'padding' => 2, 'refreshInterval' => 5
        },
        'theme' => 'dark'
      )
    end

    it 'replaces only the command and keeps the other keys in order' do
      expect { sut.run(['on']) }.to output("bar is on\n").to_stdout
      expect(read_settings)
        .to eq(
          'statusLine' => {
            'type' => 'command', 'command' => command,
            'padding' => 2, 'refreshInterval' => 5
          },
          'theme' => 'dark'
        )
    end
  end

  context 'with a command that has words before our path' do
    before do
      settings(
        'statusLine' => {
          'type' => 'command', 'command' => 'x /old/dude status_line'
        }
      )
    end

    it 'counts it as ours' do
      expect { sut.run(['on']) }.to output("bar is on\n").to_stdout
      expect(read_settings['statusLine']['command']).to eq(command)
    end
  end

  context 'with our status line at the same path' do
    before { settings('statusLine' => ours) }

    it 'changes nothing' do
      expect { sut.run(['on']) }.to output("bar is on already\n").to_stdout
      expect(read_settings).to eq('statusLine' => ours)
    end
  end

  context 'with another status line' do
    let(:other) do
      { 'type' => 'command', 'command' => '/usr/bin/tool status_line' }
    end

    before { settings('statusLine' => other) }

    it 'changes nothing and exits 1' do
      expect { sut.run(['on']) }
        .to raise_error(SystemExit, 'another status line is there')
      expect(read_settings).to eq('statusLine' => other)
    end
  end

  context 'with a file that is not valid JSON' do
    before { File.write(path, '{ "theme": ') }

    it 'changes nothing and exits 1' do
      expect { sut.run(['on']) }
        .to raise_error(SystemExit, 'settings.json is not valid JSON')
      expect(File.read(path)).to eq('{ "theme": ')
    end
  end

  context 'with a file that is not an object' do
    before { File.write(path, '[1, 2]') }

    it 'changes nothing and exits 1' do
      expect { sut.run(['on']) }
        .to raise_error(SystemExit, 'settings.json is not valid JSON')
      expect(File.read(path)).to eq('[1, 2]')
    end
  end

  describe 'off' do
    it 'takes our status line out and keeps the other keys in order' do
      settings('theme' => 'dark', 'statusLine' => ours, 'env' => { 'A' => '1' })
      expect { sut.run(['off']) }.to output("bar is off\n").to_stdout
      expect(read_settings).to eq('theme' => 'dark', 'env' => { 'A' => '1' })
    end

    it 'takes our status line out at another path' do
      old = { 'type' => 'command', 'command' => '/old/dude status_line' }
      settings('statusLine' => old)
      expect { sut.run(['off']) }.to output("bar is off\n").to_stdout
      expect(read_settings).to eq({})
    end

    it 'takes the piece choices out with our status line' do
      File.write(bar_path, JSON.generate('pieces' => { 'models' => false }))
      settings('statusLine' => ours)
      expect { sut.run(['off']) }.to output("bar is off\n").to_stdout
      expect(File.exist?(bar_path)).to be(false)
    end

    it 'takes the piece choices out with no status line' do
      File.write(bar_path, JSON.generate('pieces' => { 'models' => false }))
      settings('theme' => 'dark')
      expect { sut.run(['off']) }.to output("bar is off already\n").to_stdout
      expect(File.exist?(bar_path)).to be(false)
    end

    it 'takes a bar file that is not valid JSON out with our status line' do
      File.write(bar_path, '{ "pieces":')
      settings('statusLine' => ours)
      expect { sut.run(['off']) }.to output("bar is off\n").to_stdout
      expect(File.exist?(bar_path)).to be(false)
    end

    it 'keeps the piece choices with another status line' do
      other = { 'type' => 'command', 'command' => '/usr/bin/tool status_line' }
      File.write(bar_path, JSON.generate('pieces' => { 'models' => false }))
      settings('statusLine' => other)
      expect { sut.run(['off']) }
        .to raise_error(SystemExit, 'another status line is there')
      expect(File.exist?(bar_path)).to be(true)
    end

    it 'keeps the piece choices with a file that is not valid JSON' do
      File.write(path, '{ "theme": ')
      File.write(bar_path, JSON.generate('pieces' => { 'models' => false }))
      expect { sut.run(['off']) }
        .to raise_error(SystemExit, 'settings.json is not valid JSON')
      expect(File.exist?(bar_path)).to be(true)
    end

    it 'makes no file and says it is off already with no settings file' do
      expect { sut.run(['off']) }.to output("bar is off already\n").to_stdout
      expect(File.exist?(path)).to be(false)
    end

    it 'changes nothing and says it is off already with no status line' do
      settings('theme' => 'dark')
      expect { sut.run(['off']) }.to output("bar is off already\n").to_stdout
      expect(read_settings).to eq('theme' => 'dark')
    end

    it 'changes nothing and exits 1 with another status line' do
      other = { 'type' => 'command', 'command' => '/usr/bin/tool status_line' }
      settings('statusLine' => other)
      expect { sut.run(['off']) }
        .to raise_error(SystemExit, 'another status line is there')
      expect(read_settings).to eq('statusLine' => other)
    end

    it 'changes nothing and exits 1 with a file that is not valid JSON' do
      File.write(path, '{ "theme": ')
      expect { sut.run(['off']) }
        .to raise_error(SystemExit, 'settings.json is not valid JSON')
      expect(File.read(path)).to eq('{ "theme": ')
    end

    it 'changes nothing and exits 1 with a file that is not an object' do
      File.write(path, '[1, 2]')
      expect { sut.run(['off']) }
        .to raise_error(SystemExit, 'settings.json is not valid JSON')
      expect(File.read(path)).to eq('[1, 2]')
    end

    it 'gives back the same bytes after on' do
      data = { 'theme' => 'dark', 'env' => { 'A' => '1' } }
      original = "#{JSON.pretty_generate(data)}\n"
      File.write(path, original)
      sut.run(['on'])
      expect { sut.run(['off']) }.to output("bar is off\n").to_stdout
      expect(File.read(path)).to eq(original)
    end
  end

  describe 'the record' do
    def read_record
      JSON.parse(File.read(record_path))
    end

    it 'gets the status line it wrote' do
      settings({})
      sut.run(['on'])
      expect(read_record).to eq('statusLine' => ours)
    end

    it 'gets the entry that is in the settings after a re-aim' do
      settings(
        'statusLine' => {
          'type' => 'command',
          'command' => '/old/dude status_line', 'padding' => 2
        }
      )
      sut.run(['on'])
      expect(read_record['statusLine']).to eq(read_settings['statusLine'])
    end

    it 'is not written on bar on already' do
      settings('statusLine' => ours)
      sut.run(['on'])
      expect(File.exist?(record_path)).to be(false)
    end

    it 'loses the status line on bar off' do
      settings({})
      sut.run(['on'])
      expect { sut.run(['off']) }.to change { File.exist?(record_path) }
        .from(true).to(false)
    end

    it 'loses the status line on bar off already' do
      settings({})
      record.statusline(ours)
      expect { sut.run(['off']) }.to output("bar is off already\n").to_stdout
      expect(File.exist?(record_path)).to be(false)
    end

    it 'keeps the record with another status line' do
      other = { 'type' => 'command', 'command' => '/usr/bin/tool status_line' }
      settings('statusLine' => other)
      record.statusline(ours)
      expect { sut.run(['off']) }
        .to raise_error(SystemExit, 'another status line is there')
      expect(read_record).to eq('statusLine' => ours)
    end
  end

  describe '#on?' do
    it 'is false with no settings file and makes no file' do
      expect(sut.on?).to be(false)
      expect(File.exist?(path)).to be(false)
      expect(File.exist?(record_path)).to be(false)
    end

    it 'is true with our status line at this path and changes no byte' do
      settings('statusLine' => ours)
      before = File.read(path)
      expect(sut.on?).to be(true)
      expect(File.read(path)).to eq(before)
      expect(File.exist?(record_path)).to be(false)
    end

    it 'is false with no status line and changes no byte' do
      settings('theme' => 'dark')
      expect(sut.on?).to be(false)
      expect(read_settings).to eq('theme' => 'dark')
    end

    it 'is false with our status line at another path' do
      settings('statusLine' => ours.merge('command' => '/old/dude bar'))
      expect(sut.on?).to be(false)
    end

    it 'is false with another status line and changes no byte' do
      other = { 'type' => 'command', 'command' => '/usr/bin/tool status_line' }
      settings('statusLine' => other)
      expect(sut.on?).to be(false)
      expect(read_settings).to eq('statusLine' => other)
    end

    it 'aborts and changes no byte when settings are not valid JSON' do
      File.write(path, '{ nope')
      expect { sut.on? }
        .to raise_error(SystemExit, 'settings.json is not valid JSON')
      expect(File.read(path)).to eq('{ nope')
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
