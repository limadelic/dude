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

  def stayed = { '/h/.claude/dudes/bob' => '/real/bob' }

  def sut(homes = gone.merge(stayed))
    described_class.new(@dom, @folder, homes)
  end

  it 'moves a link whose target is a gone home' do
    link('ann', '/h/.claude/dudes/ann')
    sut.run(gone.keys, stayed.keys)
    expect(File.symlink?(File.join(@folder, 'dom/ann'))).to be true
    expect(File.symlink?(File.join(@dom, 'ann'))).to be false
  end

  it 'keeps a link to another place' do
    link('mine', '/elsewhere')
    sut.run(gone.keys, stayed.keys)
    expect(File.symlink?(File.join(@dom, 'mine'))).to be true
  end

  it 'names a link that cannot move' do
    link('ann', '/h/.claude/dudes/ann')
    allow(FileUtils).to receive(:mv).and_raise(Errno::EACCES)
    notes = sut.run(gone.keys, stayed.keys)
    expect(notes).to eq ["#{File.join(@dom, 'ann')} (cannot move)"]
  end

  it 'names a link to a stayed home and does not move it' do
    link('bob', '/h/.claude/dudes/bob/')
    notes = sut.run([], stayed.keys)
    expect(notes).to eq ["#{File.join(@dom, 'bob')} (its dude stays)"]
    expect(File.symlink?(File.join(@dom, 'bob'))).to be true
  end

  it 'names a link to a stayed home by its real path' do
    real = File.join(File.realpath(@dom), 'bob-real')
    FileUtils.mkdir_p(real)
    link('bob', real)
    homes = { '/alias/bob' => real }
    notes = sut(homes).run([], ['/alias/bob'])
    expect(notes).to eq ["#{File.join(@dom, 'bob')} (its dude stays)"]
  end

  it 'does not move a link to a stayed home that is also gone' do
    link('bob', '/h/.claude/dudes/bob')
    notes = sut.run(['/h/.claude/dudes/bob'], ['/h/.claude/dudes/bob'])
    expect(notes).to eq ["#{File.join(@dom, 'bob')} (its dude stays)"]
    expect(File.symlink?(File.join(@dom, 'bob'))).to be true
  end

  it 'does not name a link whose home is missing' do
    link('ghost', '/nowhere')
    homes = { '/h/.claude/dudes/ghost' => nil }
    expect(sut(homes).run([], [])).to eq []
  end

  it 'does nothing when there is no dom folder' do
    FileUtils.rm_r(@dom)
    links = described_class.new(@dom, @folder, gone)
    expect { links.run([], []) }.not_to raise_error
  end
end
