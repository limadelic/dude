require_relative '../../spec_helper'
require 'dude/uninstall/state_files'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::StateFiles do
  include RR::DSL

  around do |example|
    Dir.mktmpdir do |dir|
      @home = File.realpath(dir)
      @folder = File.join(@home, 'folder')
      example.run
    end
  end

  let(:sut) { described_class.new(@home, @folder) }
  let(:reason) { 'git tracks it or cannot check it' }

  def status = '{"base":{"s1":"x"},"days_left":3}'

  def cache = '{"updated_at":"2026-01-01T00:00:00Z","spend":1.5,"limit":10}'

  def text_of(path)
    { 'status.json' => status, '.spend-cache.json' => cache }.fetch(path, path)
  end

  def put(path, text = text_of(path))
    full = File.join(@home, path)
    FileUtils.mkdir_p(File.dirname(full))
    File.write(full, text)
  end

  def moved(path) = File.read(File.join(@folder, path))

  def home_has?(path) = File.exist?(File.join(@home, path))

  it 'moves the files dude wrote into the folder, same paths' do
    %w[
      dude/bar.json dude/settings.json dude/usage_cache.json
      dude/usage_cache.json.lock .spend-cache.json status.json
    ].each { put(_1) }
    expect(sut.run).to eq([])
    lock = 'dude/usage_cache.json.lock'
    expect(moved(lock)).to eq lock
    expect(moved('status.json')).to eq status
    expect(home_has?('status.json')).to be false
  end

  it 'leaves the restart file where it is' do
    put('dude/restart')
    expect(sut.run).to eq([])
    expect(home_has?('dude/restart')).to be true
  end

  it 'leaves a kept file where it is' do
    put('dude/settings.json')
    described_class.new(@home, @folder, keep: ['dude/settings.json']).run
    expect(home_has?('dude/settings.json')).to be true
  end

  it 'keeps a file that git tracks and names why' do
    put('status.json')
    system('git', '-C', @home, 'init', '-q')
    system('git', '-C', @home, 'add', 'status.json')
    expect(sut.run).to eq(["status.json (#{reason})"])
    expect(home_has?('status.json')).to be true
  end

  context 'with git that tracks the state file' do
    let(:sut) { described_class.new('/h', '/f', files: files, git: git) }
    let(:files) { Object.new }
    let(:git) { Object.new }

    let(:note) { "status.json (#{reason})" }

    before do
      stub(files).file? { _1 == '/h/status.json' }
      stub(git).tracked?('/h/status.json') { true }
    end

    it('keeps the file and names why') { expect(sut.run).to eq [note] }
  end

  context 'with a status file that cannot be read' do
    let(:sut) { described_class.new('/h', '/f', files: files, git: git) }
    let(:files) { Object.new }
    let(:git) { Object.new }

    let(:note) { 'status.json (not written by dude)' }

    before do
      stub(files).file? { _1 == '/h/status.json' }
      stub(files).read('/h/status.json') { raise Errno::EACCES }
      stub(git).tracked? { false }
    end

    it('keeps the file, names it and goes on') { expect(sut.run).to eq [note] }
  end

  it 'keeps a file that git cannot run to check and names why' do
    put('status.json')
    allow(Open3).to receive(:capture3).and_raise(Errno::ENOENT)
    expect(sut.run).to eq(["status.json (#{reason})"])
    expect(home_has?('status.json')).to be true
  end

  it 'names a file that cannot move' do
    put('status.json')
    allow(FileUtils).to receive(:mv).and_raise(Errno::EACCES)
    expect(sut.run).to eq(['status.json (cannot move)'])
  end

  it 'keeps a state file that is not a dude object and names it' do
    texts = ['[1]', '{}', '{"mine":1}', '{"base":{},"mine":1}', 'not json']
    texts.each do |text|
      put('status.json', text)
      expect(sut.run).to eq(['status.json (not written by dude)'])
      expect(home_has?('status.json')).to be true
    end
  end

  it 'keeps a cache file with a key dude does not write' do
    put('.spend-cache.json', '{"updated_at":"x","mine":1}')
    expect(sut.run).to eq(['.spend-cache.json (not written by dude)'])
    expect(home_has?('.spend-cache.json')).to be true
  end

  context 'with files of the user beside the state' do
    let(:sut) { described_class.new('/h', '/f', files: files, git: git) }
    let(:files) { Object.new }
    let(:git) { Object.new }
    let(:mover) { Dude::Uninstall::Mover }
    let(:there) do
      %w[
        /h/skills/mine/SKILL.md /h/agents/mine.md /h/hooks/mine.rb
        /h/shell.zshrc /h/dude/bar.json /h/status.json
      ]
    end

    before do
      stub(files).file? { there.include?(_1) }
      stub(files).read('/h/status.json') { '{"spent":1}' }
      stub(git).tracked? { false }
      mock(mover).move('/h/dude/bar.json', '/f/dude/bar.json') { true }
      mock(mover).move('/h/status.json', '/f/status.json') { true }
      dont_allow(files).write
      others = there - %w[/h/dude/bar.json /h/status.json]
      others.each { dont_allow(mover).move(_1, anything) }
    end

    it('moves only the state') { expect(sut.run).to eq [] }
  end
end
