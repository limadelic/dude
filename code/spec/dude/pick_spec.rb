require_relative '../spec_helper'
require_relative '../../lib/dude/pick'
require_relative '../../lib/dude/transcript/dude_registry'
require_relative '../../lib/dude/loops/agents'
require_relative '../../lib/dude/helpers/switch_command'
require 'json'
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
    FileUtils.mkdir_p(dude_dir)
    write_roster(silos)
    File.write(File.join(dude_dir, 'off.json'), '{}')
  end

  after { ENV['HOME'] = @old_home }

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
    expect(pick('nobody', 'off')).to eq(['no dude named nobody', []])
  end

  it 'refuses a set too wide' do
    expect(pick('*', 'off')).to eq(['failed: set too wide', []])
  end

  it 'takes exactly the names the command takes for a glob' do
    words = %w[fi* off]
    command = Dude::Helpers::SwitchCommand.new(words, registry)
    expect(names(pick(*words))).to eq(command.targets.map(&:name))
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
    expect(pick('fox', 'off'))
      .to eq(['more than one dude named fox: donny⑂ fox, finch⑂ fox', []])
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
    expect(pick('fox', 'rules'))
      .to eq(['more than one dude named fox: donny⑂ fox, finch⑂ fox', []])
  end

  it 'refuses when claude is not on the path' do
    stub(agents).rows { raise Dude::Dudes::Claude::Missing }
    expect(pick('walter', 'off')).to eq(['claude is not on PATH', []])
  end

  it 'refuses a command word as the name to move' do
    expect(pick('mv', 'on')).to eq(['failed: on is a command, use @on', []])
  end

  it 'renames a removed dude that has the name of a live one in memory only' do
    write_roster(silos.merge('walter' => { 'id' => 'old', 'removed' => true }))
    live = { 'name' => 'walter', 'sessionId' => 'live', 'state' => 'running' }
    stub(agents).rows { [live] }
    before = tree
    expect(pick('walter', 'off')).to eq([nil, [['walter1', 'live']]])
    expect(tree).to eq(before)
  end

  it 'renames a removed dude for a star in memory only' do
    write_roster(silos.merge('walter' => { 'id' => 'old', 'removed' => true }))
    live = { 'name' => 'walter', 'sessionId' => 'live', 'state' => 'running' }
    stub(agents).rows { [live] }
    before = tree
    expect(pick('wal*', 'off')).to eq([nil, [['walter1', 'live']]])
    expect(pick('wal*', 'off')).to eq(pick('wal*', 'off'))
    expect(tree).to eq(before)
  end

  it 'renames a removed dude of a dom in memory only' do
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
    expect(pick('dom', 'fig', 'off')).to eq([nil, [['fig.one1', 'live']]])
    expect(pick('dom', 'fig', 'off')).to eq(pick('dom', 'fig', 'off'))
    expect(tree).to eq(before)
  end
end
