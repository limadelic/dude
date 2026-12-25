require_relative '../../spec_helper'
require 'dude/uninstall/state_files'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::StateFiles do
  around do |example|
    Dir.mktmpdir do |dir|
      @home = File.realpath(dir)
      @folder = File.join(@home, 'folder')
      example.run
    end
  end

  let(:sut) { described_class.new(@home, @folder) }

  def put(path)
    full = File.join(@home, path)
    FileUtils.mkdir_p(File.dirname(full))
    File.write(full, path)
  end

  def moved(path) = File.read(File.join(@folder, path))

  def home_has?(path) = File.exist?(File.join(@home, path))

  it 'moves the files dude wrote into the folder, same paths' do
    %w[
      dude/bar.json dude/settings.json dude/usage_cache.json
      dude/usage_cache.json.lock .spend-cache.json status.json
    ].each { put(_1) }
    allow(sut).to receive(:system).and_return(false)
    expect(sut.run).to eq([])
    lock = 'dude/usage_cache.json.lock'
    expect(moved(lock)).to eq lock
    expect(moved('status.json')).to eq 'status.json'
    expect(home_has?('status.json')).to be false
  end

  it 'leaves the restart file where it is' do
    put('dude/restart')
    allow(sut).to receive(:system).and_return(false)
    expect(sut.run).to eq([])
    expect(home_has?('dude/restart')).to be true
  end

  it 'leaves a kept file where it is' do
    put('dude/settings.json')
    allow(sut).to receive(:system).and_return(false)
    described_class.new(@home, @folder, keep: ['dude/settings.json']).run
    expect(home_has?('dude/settings.json')).to be true
  end

  it 'keeps a file that git tracks' do
    put('status.json')
    allow(sut).to receive(:system).and_return(true)
    expect(sut.run).to eq(['status.json'])
    expect(home_has?('status.json')).to be true
  end

  it 'keeps a file that git cannot run to check' do
    put('status.json')
    allow(sut).to receive(:system).and_return(nil)
    expect(sut.run).to eq(['status.json'])
    expect(home_has?('status.json')).to be true
  end

  it 'moves a file when the home is no git repo' do
    put('status.json')
    allow(sut).to receive(:system).and_return(false)
    expect(sut.run).to eq([])
    expect(moved('status.json')).to eq 'status.json'
  end
end
