require 'tmpdir'
require 'fileutils'
require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/hold'

describe Dude::Dudes::Talk::Hold do
  include RR::DSL

  around { |ex| Dir.mktmpdir { |dir| @home = dir; ex.run } }
  let(:home) { @home }

  before { stub(Dir).home { home } }

  OLD = 'aaaa1111-0000-4000-8000-000000000001'
  LIVE = 'bbbb2222-0000-4000-8000-000000000002'

  def write(dir, text)
    FileUtils.mkdir_p("#{home}/.claude/jobs/#{dir}")
    File.write("#{home}/.claude/jobs/#{dir}/state.json", text)
  end

  def job(sid, flags)
    JSON.generate(sessionId: sid, name: 'donny', respawnFlags: flags)
  end

  def live(sid)
    [
      {
        'id' => 'live', 'name' => 'donny', 'state' => 'idle',
        'sessionId' => sid
      }
    ]
  end

  def out(mode = 'default')
    init = { type: 'system', subtype: 'init', permissionMode: mode }
    "#{JSON.generate(init)}\n"
  end

  def held?(rows, mode = 'default')
    described_class.new('donny', out(mode), rows).held?
  end

  it 'holds when the dude runs with no prompts and the sender does not' do
    write('live', job(LIVE, ['--dangerously-skip-permissions']))
    expect(held?(live(LIVE), 'default')).to be true
  end

  it 'sends when the sender runs with no prompts and the dude does not' do
    write('live', job(LIVE, ['--name', 'donny']))
    expect(held?(live(LIVE), 'bypassPermissions')).to be false
  end

  it 'sends when both run with no prompts' do
    write('live', job(LIVE, ['--dangerously-skip-permissions']))
    expect(held?(live(LIVE), 'bypassPermissions')).to be false
  end

  it 'sends when both run with prompts' do
    write('live', job(LIVE, ['--name', 'donny']))
    expect(held?(live(LIVE), 'default')).to be false
  end

  it 'sends when the state file is missing' do
    expect(held?(live(LIVE), 'default')).to be false
  end

  it 'sends when the state file is broken' do
    write('live', '{not json')
    expect(held?(live(LIVE), 'default')).to be false
  end

  it 'sends when the state file is no hash' do
    write('live', '[1]')
    expect(held?(live(LIVE), 'default')).to be false
  end

  it 'holds when a broken state file of another dude sorts first' do
    write('aaa', '{not json')
    write('live', job(LIVE, ['--dangerously-skip-permissions']))
    expect(held?(live(LIVE), 'default')).to be true
  end

  it 'holds on the live job when the old job of the name sorts first' do
    write('aaa', job(OLD, ['--name', 'donny']))
    write('live', job(LIVE, ['--dangerously-skip-permissions']))
    expect(held?(live(LIVE), 'default')).to be true
  end

  it 'holds on the live job when the old job of the name sorts last' do
    write('live', job(LIVE, ['--dangerously-skip-permissions']))
    write('zzz', job(OLD, ['--name', 'donny']))
    expect(held?(live(LIVE), 'default')).to be true
  end

  it 'sends when there is no live row' do
    write('live', job(LIVE, ['--dangerously-skip-permissions']))
    expect(held?([], 'default')).to be false
  end

  it 'holds when the mode is given as two entries' do
    flags = ['--permission-mode', 'bypassPermissions']
    write('live', job(LIVE, flags))
    expect(held?(live(LIVE), 'default')).to be true
  end

  it 'holds when the mode is given with an equals sign' do
    write('live', job(LIVE, ['--permission-mode=bypassPermissions']))
    expect(held?(live(LIVE), 'default')).to be true
  end

  it 'sends when the mode is another one' do
    write('live', job(LIVE, ['--permission-mode', 'plan']))
    expect(held?(live(LIVE), 'default')).to be false
  end

  it 'sends when the sender gives no permission mode' do
    write('live', job(LIVE, ['--dangerously-skip-permissions']))
    line = "#{JSON.generate(type: 'system', subtype: 'init')}\n"
    expect(described_class.new('donny', line, live(LIVE)).held?).to be false
  end

  it 'holds when a blank line comes before the system line' do
    write('live', job(LIVE, ['--dangerously-skip-permissions']))
    sender = described_class.new('donny', "\n#{out}", live(LIVE))
    expect(sender.held?).to be true
  end

  it 'sends when the sender output is no hash' do
    write('live', job(LIVE, ['--dangerously-skip-permissions']))
    expect(described_class.new('donny', "[1]\n", live(LIVE)).held?).to be false
  end
end
