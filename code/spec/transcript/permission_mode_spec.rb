require 'json'
require 'tmpdir'
require_relative '../spec_helper'
require_relative '../../lib/dude/transcript/permission_mode'

describe Dude::Transcript::PermissionMode do
  def mode(mode) = JSON.generate('type' => 'system', 'permissionMode' => mode)

  def read(*lines)
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'session.jsonl')
      File.write(path, lines.map { |line| "#{line}\n" }.join)
      described_class.new(path).call
    end
  end

  it 'gives the last mode when it is bypass' do
    expect(read(mode('default'), mode('bypassPermissions')))
      .to eq('bypassPermissions')
  end

  it 'gives the last mode when a bypass came before it' do
    expect(read(mode('bypassPermissions'), mode('default'))).to eq('default')
  end

  it 'ignores a message text that holds the word' do
    text = '"permissionMode":"bypassPermissions"'
    line = JSON.generate('type' => 'user', 'text' => text)
    expect(read(line)).to be_nil
  end

  it 'gives the last of three modes in one chunk' do
    last = mode('bypassPermissions')
    expect(read(last, mode('default'), last)).to eq('bypassPermissions')
  end

  it 'skips a last line cut in half and reads the line before' do
    cut = '{"type":"system","permissionMode":"default","ti'
    expect(read(mode('bypassPermissions'), cut)).to eq('bypassPermissions')
  end

  it 'reads a mode that is far from the end of a big file' do
    filler = JSON.generate('text' => 'x' * 200_000)
    expect(read(mode('bypassPermissions'), filler)).to eq('bypassPermissions')
  end

  it 'reads the last mode past a line longer than a chunk' do
    filler = JSON.generate('text' => 'x' * 200_000)
    lines = [mode('default'), mode('bypassPermissions'), filler]
    expect(read(*lines)).to eq('bypassPermissions')
  end

  it 'reads a mode line that lies over the border of two chunks' do
    tail = 'y' * 65_505
    expect(read(mode('default'), mode('bypassPermissions'), tail))
      .to eq('bypassPermissions')
  end

  it 'ignores a mode that is not on the top level' do
    nested = { 'permissionMode' => 'bypassPermissions' }
    expect(read(JSON.generate('message' => nested))).to be_nil
  end

  it 'gives nil when no line has the key' do
    expect(read(JSON.generate('type' => 'user'))).to be_nil
  end

  it 'gives nil when the file cannot be read' do
    expect(described_class.new('/fixture/none/session.jsonl').call).to be_nil
  end
end
