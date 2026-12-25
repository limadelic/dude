require_relative '../../spec_helper'
require 'dude/uninstall/links'
require 'tmpdir'

describe Dude::Uninstall::Links do
  around do |example|
    Dir.mktmpdir do |dir|
      @dom = File.join(File.realpath(dir), 'dom')
      @folder = File.join(File.realpath(dir), 'folder')
      Dir.mkdir(@dom)
      example.run
    end
  end

  def link(name, target) = File.symlink(target, File.join(@dom, name))

  def gone = { '/h/.claude/dudes/ann' => nil }

  it 'moves a link whose target is a gone home' do
    link('ann', '/h/.claude/dudes/ann')
    described_class.new(@dom, @folder, gone).run(gone.keys)
    expect(File.symlink?(File.join(@folder, 'dom/ann'))).to be true
    expect(File.symlink?(File.join(@dom, 'ann'))).to be false
  end

  it 'keeps a link to another place' do
    link('mine', '/elsewhere')
    described_class.new(@dom, @folder, gone).run(gone.keys)
    expect(File.symlink?(File.join(@dom, 'mine'))).to be true
  end

  it 'names a link that cannot move' do
    link('ann', '/h/.claude/dudes/ann')
    allow(FileUtils).to receive(:mv).and_raise(Errno::EACCES)
    notes = described_class.new(@dom, @folder, gone).run(gone.keys)
    expect(notes).to eq ["#{File.join(@dom, 'ann')} (cannot move)"]
  end

  it 'does nothing when there is no dom folder' do
    FileUtils.rm_r(@dom)
    links = described_class.new(@dom, @folder, gone)
    expect { links.run([]) }.not_to raise_error
  end
end
