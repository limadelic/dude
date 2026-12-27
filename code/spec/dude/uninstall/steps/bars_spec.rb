require_relative '../../../spec_helper'
require 'dude/uninstall/steps/bars'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::Steps::Bars do
  around do |example|
    Dir.mktmpdir do |dir|
      @home = File.realpath(dir)
      @folder = File.join(@home, 'folder')
      example.run
    end
  end

  let(:bars) { File.join(@home, 'dude', 'bars') }
  let(:now) { '{"input":"{}","window":null,"log":{},"models":{}}' }

  def put(name, text = now)
    FileUtils.mkdir_p(bars)
    File.write(File.join(bars, name), text)
  end

  def run = described_class.new(@home, @folder).run

  def moved?(name) = File.file?(File.join(@folder, 'dude', 'bars', name))

  def home_has?(name) = File.exist?(File.join(bars, name))

  it 'moves the bar files of every shape a past version wrote' do
    put('a-1.json', now)
    put('b-2.json', '{"input":"{}","window":null,"log":{}}')
    put('c-3.json', '{"input":"{}","window":null}')
    run

    expect(%w[a-1.json b-2.json c-3.json].map { moved?(_1) }).to all(be true)
  end

  it 'moves a leftover temp file that has a dude shape' do
    put('a-1.json.tmp.42')
    run

    expect(moved?('a-1.json.tmp.42')).to be true
  end

  it 'stays for a temp name with other text' do
    put('a-1.json.tmp.42', 'my notes')
    run

    expect(home_has?('a-1.json.tmp.42')).to be true
  end

  it 'names a bars folder that it cannot read' do
    put('a-1.json')
    allow(Dir).to receive(:children).with(bars).and_raise(Errno::EACCES)

    expect(run).to eq ['dude/bars (cannot read)']
  end

  context 'with a file of the user beside the bar files' do
    let(:names) { %w[bar-one.json bar-two.json mine.json] }

    def left = names.select { home_has?(_1) }

    before { names.zip([now, now, '{"mine":1}']) { put(*_1) } }

    it('names nothing') { expect(run).to eq [] }

    it 'takes out only the bar files' do
      expect { run }.to change { left }.to(['mine.json'])
    end
  end

  it 'moves a dude bar file and names nothing' do
    put('bar-one.json', now)
    expect(run).to eq []
    expect(moved?('bar-one.json')).to be true
  end

  it 'stays for a file that is not JSON or not an object' do
    put('a-1.json', 'nope')
    put('b-2.json', '[1]')
    run

    expect(home_has?('a-1.json') && home_has?('b-2.json')).to be true
  end

  it 'stays for a name that is not a session id' do
    put('a.b.json', now)
    run

    expect(home_has?('a.b.json')).to be true
  end

  it 'stays for a symlink' do
    FileUtils.mkdir_p(bars)
    File.symlink(File.join(@home, 'target'), File.join(bars, 'a-1.json'))
    run

    expect(File.symlink?(File.join(bars, 'a-1.json'))).to be true
  end

  it 'stays for a file that git tracks' do
    put('a-1.json', now)
    system('git', '-C', @home, 'init', '-q')
    system('git', '-C', @home, 'add', 'dude/bars/a-1.json')
    run

    expect(home_has?('a-1.json')).to be true
  end

  it 'stays for everything when git cannot run' do
    put('a-1.json', now)
    allow(Open3).to receive(:capture3).and_raise(Errno::ENOENT)
    run

    expect(home_has?('a-1.json')).to be true
  end

  it 'stays for everything when git fails inside a repo' do
    put('a-1.json', now)
    FileUtils.mkdir_p(File.join(@home, '.git'))
    allow(Open3).to receive(:capture3)
      .and_return(['', '', double(success?: false)])
    run

    expect(home_has?('a-1.json')).to be true
  end

  it 'removes the bars folder when it is empty' do
    put('a-1.json', now)
    run

    expect(Dir.exist?(bars)).to be false
  end

  it 'keeps the bars folder when a file stays' do
    put('mine.json', '{"mine":1}')
    run

    expect(Dir.exist?(bars)).to be true
  end

  it 'does not touch a symlinked bars folder' do
    target = File.join(@home, 'target')
    FileUtils.mkdir_p(target)
    FileUtils.mkdir_p(File.join(@home, 'dude'))
    File.write(File.join(target, 'a-1.json'), now)
    File.symlink(target, bars)
    run

    expect(File.file?(File.join(target, 'a-1.json'))).to be true
  end
end
