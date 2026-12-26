require 'tmpdir'
require 'fileutils'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/hold'

describe Dude::Dudes::Hold do
  include RR::DSL

  around { |ex| Dir.mktmpdir { |dir| @home = dir; ex.run } }
  let(:home) { @home }

  before { stub(Dir).home { home } }

  def write(text)
    FileUtils.mkdir_p("#{home}/.claude/jobs/donny")
    File.write("#{home}/.claude/jobs/donny/state.json", text)
  end

  def job(flags)
    JSON.generate(name: 'donny', respawnFlags: flags)
  end

  def out(mode = 'default')
    init = { type: 'system', subtype: 'init', permissionMode: mode }
    "#{JSON.generate(init)}\n"
  end

  def held?(mode = 'default')
    described_class.new('donny', out(mode)).held?
  end

  it 'holds when the dude runs with no prompts and the sender does not' do
    write(job(['--name', 'donny', '--dangerously-skip-permissions']))
    expect(held?('default')).to be true
  end

  it 'holds when the sender runs with no prompts and the dude does not' do
    write(job(['--name', 'donny']))
    expect(held?('bypassPermissions')).to be true
  end

  it 'sends when both run with no prompts' do
    write(job(['--dangerously-skip-permissions']))
    expect(held?('bypassPermissions')).to be false
  end

  it 'sends when both run with prompts' do
    write(job(['--name', 'donny']))
    expect(held?('default')).to be false
  end

  it 'sends when the state file is missing' do
    expect(held?('default')).to be false
  end

  it 'sends when the state file is broken' do
    write('{not json')
    expect(held?('default')).to be false
  end

  it 'sends when the sender gives no permission mode' do
    write(job(['--dangerously-skip-permissions']))
    line = "#{JSON.generate(type: 'system', subtype: 'init')}\n"
    expect(described_class.new('donny', line).held?).to be false
  end
end
