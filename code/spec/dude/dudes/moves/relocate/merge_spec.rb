require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/merge'
require 'tmpdir'

describe Dude::Dudes::Moves::Relocate::Merge do
  let(:root) { Dir.mktmpdir }
  let(:from) { File.join(root, 'fig') }
  let(:to) { File.join(root, 'plum') }

  before { allow_output }

  def allow_output = $stdout = StringIO.new

  after do
    $stdout = STDOUT
    FileUtils.remove_entry(root)
  end

  def put(home, name, text)
    path = File.join(home, name)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def text(name) = File.read(File.join(to, name))

  def merge = described_class.new(from, to).call

  it 'keeps a .bak that is there already' do
    put(from, 'CLAUDE.local.md', 'moved')
    put(to, 'CLAUDE.local.md', 'there')
    put(to, 'CLAUDE.local.md.bak', 'first')
    merge

    expect(text('CLAUDE.local.md')).to eq('moved')
    expect(text('CLAUDE.local.md.bak')).to eq('first')
    expect(text('CLAUDE.local.md.bak2')).to eq('there')
  end

  it 'moves a link as a link and leaves its folder alone' do
    put(root, 'shared/rules.md', 'rules')
    put(to, 'skills/own.md', 'own')
    FileUtils.mkdir_p(from)
    File.symlink(File.join(root, 'shared'), File.join(from, 'skills'))
    merge

    expect(File.read(File.join(root, 'shared/rules.md'))).to eq('rules')
    expect(File.symlink?(File.join(to, 'skills.bak'))).to be(true)
    expect(text('skills/own.md')).to eq('own')
  end

  it 'does nothing when the old home is not there' do
    merge

    expect(File.exist?(to)).to be(false)
  end
end
