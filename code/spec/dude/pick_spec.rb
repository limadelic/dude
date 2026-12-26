require_relative '../spec_helper'
require_relative '../../lib/dude/pick'
require_relative '../../lib/dude/transcript/dude_registry'
require_relative '../../lib/dude/loops/agents'
require_relative '../../lib/dude/helpers/switch_command'
require 'json'
require 'stringio'
require 'tmpdir'
require 'fileutils'

describe Dude::Pick do
  include RR::DSL

  let(:home) { Dir.mktmpdir }
  let(:dude_dir) { File.join(home, '.claude', 'dude') }
  let(:roster_path) { File.join(dude_dir, 'roster.json') }
  let(:silos) do
    {
      'walter' => { 'id' => 'w1', 'type' => 'solo' },
      'donny' => { 'id' => 'd1', 'type' => 'solo' },
      'finch' => { 'id' => 'f1', 'type' => 'solo' },
      'fig.one' => { 'id' => 'g1', 'type' => 'core', 'dom' => 'fig' }
    }
  end
  let(:doms) { { 'fig' => { 'label' => '~/dom/fig🔴' } } }
  let(:registry) do
    Dude::Transcript::DudeRegistry.new(roster_path).tap(&:load)
  end
  let(:agents) { Object.new }
  before do
    @old_home = ENV['HOME']
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows { [] }
    ENV.delete('CLAUDE_CODE_SESSION_ID')
    ENV['HOME'] = home
    stub(Dude::Transcript::DudeRegistry).path { roster_path }
    @old_path = ENV['PATH']
    bin = File.join(home, 'bin')
    FileUtils.mkdir_p(bin)
    File.write(File.join(bin, 'claude'), "#!/bin/sh\nexit 0\n")
    File.chmod(0o755, File.join(bin, 'claude'))
    ENV['PATH'] = "#{bin}:#{@old_path}"
    FileUtils.mkdir_p(dude_dir)
    write_roster(silos)
    File.write(File.join(dude_dir, 'off.json'), '{}')
  end

  after do
    ENV['HOME'] = @old_home
    ENV['PATH'] = @old_path
  end

  def write_roster(rows)
    File.write(roster_path, JSON.generate('silos' => rows, 'doms' => doms))
    registry.load
  end

  def tree
    Dir[File.join(home, '**', '*')].sort.map do |path|
      [path, File.directory?(path) ? nil : File.binread(path)]
    end
  end

  def pick(*words) = described_class.new(words, registry).call

  def names(result) = result.last.map(&:first)

  def removed_silos
    silos.merge(
      'walter' => { 'id' => 'old', 'removed' => true },
      'fig.one' => {
        'id' => 'old2', 'type' => 'core', 'dom' => 'fig', 'removed' => true
      }
    )
  end

  def live_rows
    [live_row('walter', 'live'), live_row('fig.one', 'live2')]
  end

  def live_row(name, id)
    { 'name' => name, 'id' => id, 'sessionId' => id, 'state' => 'running' }
  end

  def printed(names, verb)
    names.map { |name| verb == :off ? "off: #{name}" : "#{name} is on already" }
  end

  def shown(text)
    text.lines.map(&:chomp).grep(/\Aon: |\Aoff: | is on already\z/)
  end

  def run_real(words, verb)
    shown(capture { send_command(words, verb) })
  end

  def send_command(words, verb)
    command = Dude::Helpers::SwitchCommand.new(sentence(words).words, registry)
    verb == :off ? command.off : command.on
  end

  def sentence(words)
    checked = Dude::Helpers::Cli.checked(words, registry)
    Dude::Helpers::SentenceCommand.new(checked, registry)
  end

  def capture
    out = StringIO.new
    swap(out) { yield }
    out.string
  end

  def swap(out)
    $stdout = out
    yield
  rescue SystemExit
  ensure
    $stdout = STDOUT
  end

  it 'picks one name for off' do
    expect(pick('walter', 'off')).to eq([nil, [['walter', 'w1']]])
  end

  it 'picks one name for on with the name first' do
    expect(pick('on', 'walter')).to eq([nil, [['walter', 'w1']]])
  end

  it 'picks several names' do
    expect(names(pick('walter', 'donny', 'on')))
      .to match_array(%w[walter donny])
  end

  it 'picks the default dude for off with no name' do
    dude = { 'id' => 'x1', 'type' => 'solo' }
    write_roster(silos.merge(Dude::Name::DEFAULT => dude))
    expect(pick('off')).to eq([nil, [[Dude::Name::DEFAULT, 'x1']]])
  end

  it 'picks the names of a glob' do
    expect(names(pick('fi*', 'off'))).to match_array(%w[finch fig.one])
  end

  it 'picks the names of a dom' do
    expect(names(pick('dom', 'fig', 'off'))).to eq(%w[fig.one])
  end

  it 'refuses a missing dude' do
    expect(pick('nobody', 'off')).to eq(['failed: no dude named nobody', []])
  end

  it 'refuses a set too wide' do
    expect(pick('*', 'off'))
      .to eq(['failed: that means more than one dude: name one', []])
  end

  it 'takes exactly the names the command takes for a glob' do
    words = %w[fi* off]
    command = Dude::Helpers::SwitchCommand.new(words, registry)
    expect(names(pick(*words))).to eq(command.targets.map(&:name))
  end

  it 'takes the names the real command prints and writes' do
    stub(agents).rows { live_rows }
    {
      %w[off walter] => :off, %w[off wal*] => :off, %w[off dom fig] => :off,
      %w[on wal*] => :on, %w[on dom fig] => :on
    }.each do |words, verb|
      write_roster(removed_silos)
      File.write(File.join(dude_dir, 'off.json'), '{}')
      before = tree
      names = pick(*words).last.map(&:first)
      expect(tree).to eq(before)
      expect(run_real(words, verb)).to eq(printed(names, verb))
      next unless verb == :off

      names.each do |name|
        expect(File.read(File.join(dude_dir, 'off.json'))).to include(name)
      end
    end
  end

  it 'writes no file and prints nothing' do
    before = tree
    expect { 2.times { pick('walter', 'off') } }
      .to output('').to_stdout.and output('').to_stderr
    expect(tree).to eq(before)
  end

  it 'gives the same answer twice' do
    expect(pick('donny', 'off')).to eq(pick('donny', 'off'))
  end

  it 'refuses a fork name that two dudes share' do
    write_roster(
      silos.merge(
        'donny⑂ fox' => { 'id' => 'a1', 'type' => 'fork', 'parent' => 'donny' },
        'finch⑂ fox' => { 'id' => 'b1', 'type' => 'fork', 'parent' => 'finch' }
      )
    )
    text = 'failed: more than one dude named fox: donny⑂ fox, finch⑂ fox'
    expect(pick('fox', 'off')).to eq([text, []])
  end

  it 'refuses a dashed word with the usage' do
    expect(pick('--gecko', 'walter', 'off'))
      .to eq([Dude::Helpers::Usage::TEXT, []])
  end

  it 'refuses ls as the filter of off with the usage' do
    expect(pick('off', 'ls')).to eq([Dude::Helpers::Usage::TEXT, []])
  end

  it 'refuses a section word with a name two dudes share' do
    write_roster(
      silos.merge(
        'donny⑂ fox' => { 'id' => 'a1', 'type' => 'fork', 'parent' => 'donny' },
        'finch⑂ fox' => { 'id' => 'b1', 'type' => 'fork', 'parent' => 'finch' }
      )
    )
    text = 'failed: more than one dude named fox: donny⑂ fox, finch⑂ fox'
    expect(pick('fox', 'rules')).to eq([text, []])
  end

  it 'refuses when claude is not on the path' do
    stub(agents).rows { raise Dude::Dudes::Claude::Missing }
    expect(pick('walter', 'off')).to eq(['claude is not on PATH', []])
  end

  it 'refuses a command word as the name to move' do
    expect(pick('mv', 'on')).to eq(['failed: on is a command, use @on', []])
  end

  it 'keeps the name of a live dude that a removed dude had in memory only' do
    write_roster(silos.merge('walter' => { 'id' => 'old', 'removed' => true }))
    live = { 'name' => 'walter', 'sessionId' => 'live', 'state' => 'running' }
    stub(agents).rows { [live] }
    before = tree
    expect(pick('walter', 'off')).to eq([nil, [['walter', 'live']]])
    expect(tree).to eq(before)
  end

  it 'keeps the name of a live dude for a star in memory only' do
    write_roster(silos.merge('walter' => { 'id' => 'old', 'removed' => true }))
    live = { 'name' => 'walter', 'sessionId' => 'live', 'state' => 'running' }
    stub(agents).rows { [live] }
    before = tree
    expect(pick('wal*', 'off')).to eq([nil, [['walter', 'live']]])
    expect(pick('wal*', 'off')).to eq(pick('wal*', 'off'))
    expect(tree).to eq(before)
  end

  it 'keeps the name of a live dude of a dom in memory only' do
    write_roster(
      silos.merge(
        'fig.one' => {
          'id' => 'old', 'type' => 'core', 'dom' => 'fig', 'removed' => true
        }
      )
    )
    live = { 'name' => 'fig.one', 'sessionId' => 'live', 'state' => 'running' }
    stub(agents).rows { [live] }
    before = tree
    expect(pick('dom', 'fig', 'off')).to eq([nil, [['fig.one', 'live']]])
    expect(pick('dom', 'fig', 'off')).to eq(pick('dom', 'fig', 'off'))
    expect(tree).to eq(before)
  end
end
