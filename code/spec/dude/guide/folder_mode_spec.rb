require 'tmpdir'
require_relative '../../../lib/dude/guide/folder_mode'

RSpec.describe Dude::Guide::FolderMode do
  def folder_with(text)
    dir = Dir.mktmpdir('on3')
    FileUtils.mkdir_p(File.join(dir, '.claude'))
    File.write(File.join(dir, '.claude', 'settings.json'), text) if text
    dir
  end

  it 'reads bypassPermissions from the start folder' do
    dir = folder_with('{"permissions":{"defaultMode":"bypassPermissions"}}')
    expect(described_class.new(dir).mode).to eq 'bypassPermissions'
  end

  it 'is not known for bad JSON' do
    expect(described_class.new(folder_with('{')).mode).to eq :unknown
  end

  it 'is not known for a settings root that is an array' do
    expect(described_class.new(folder_with('[]')).mode).to eq :unknown
  end

  it 'is not known when permissions is not a hash' do
    dir = folder_with('{"permissions":"bypassPermissions"}')
    expect(described_class.new(dir).mode).to eq :unknown
  end

  it 'is nil when the folder names no mode' do
    expect(described_class.new(folder_with('{}')).mode).to be_nil
  end

  it 'reads the local file before the shared one' do
    dir = folder_with('{"permissions":{"defaultMode":"acceptEdits"}}')
    File.write(
      File.join(dir, '.claude', 'settings.local.json'),
      '{"permissions":{"defaultMode":"bypassPermissions"}}'
    )
    expect(described_class.new(dir).mode).to eq 'bypassPermissions'
  end

  it 'is not known for an unreadable file' do
    dir = folder_with('{}')
    path = File.join(dir, '.claude', 'settings.json')
    File.chmod(0, path)
    expect(described_class.new(dir).mode).to eq :unknown
  end
end
