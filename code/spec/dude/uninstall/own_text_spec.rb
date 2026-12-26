require_relative '../../spec_helper'
require 'dude/uninstall/own_text'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::OwnText do
  around do |example|
    Dir.mktmpdir do |dir|
      @home = File.join(File.realpath(dir), 'ann')
      FileUtils.mkdir_p(@home)
      example.run
    end
  end

  def write(file, text) = File.binwrite(File.join(@home, file), text)

  def dude?(dom = nil) = described_class.new(@home, 'ann', dom).dude?

  def dude_files(local: "# ann\n", claude: "You are ann.\n")
    write('CLAUDE.md', claude)
    write('CLAUDE.local.md', local)
  end

  it 'is true for the two files dude writes' do
    dude_files
    expect(dude?).to be true
  end

  it 'is true with the solo line when the row has a dom' do
    dude_files(claude: "You are ann, a solo of fig.\n")
    expect(dude?('fig')).to be true
  end

  it 'is false when the local is edited' do
    dude_files(local: "# ann\nmine\n")
    expect(dude?).to be false
  end

  it 'is false when one file is missing' do
    write('CLAUDE.md', "You are ann.\n")
    expect(dude?).to be false
  end

  it 'is false with one more entry, hidden or not' do
    dude_files
    write('.notes', 'mine')
    expect(dude?).to be false
  end

  it 'is false when a file is a link, even to the same text' do
    write('other.md', "# ann\n")
    write('CLAUDE.md', "You are ann.\n")
    link = File.join(@home, 'CLAUDE.local.md')
    File.symlink(File.join(@home, 'other.md'), link)
    expect(dude?).to be false
  end
end
