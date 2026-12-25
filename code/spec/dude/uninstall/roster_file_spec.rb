require_relative '../../spec_helper'
require 'dude/uninstall/roster_file'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::RosterFile do
  around do |example|
    Dir.mktmpdir do |dir|
      @home = File.realpath(dir)
      @folder = File.join(@home, 'folder')
      example.run
    end
  end

  let(:sut) { described_class.new(@home, @folder) }
  let(:path) { File.join(@home, 'dude/roster.json') }
  let(:copy) { File.join(@folder, 'dude/roster.json') }

  def write(data)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, data.is_a?(String) ? data : JSON.generate(data))
  end

  def stored = JSON.parse(File.read(path))

  it 'has no rows when there is no roster' do
    expect(sut.rows).to eq({})
  end

  it 'has no rows when the roster is not valid JSON' do
    write('{ nope')
    expect(sut.rows).to be_nil
  end

  it 'has no rows when silos is not a hash' do
    write('silos' => [1], 'doms' => {})
    expect(sut.rows).to be_nil
  end

  it 'moves the roster when every silo row went' do
    write('silos' => { 'a' => { 'home' => '/x' } }, 'doms' => {})
    expect(sut.run(['a'])).to eq []
    expect(File.exist?(path)).to be false
    expect(File.exist?(File.join(@folder, 'dude/roster.json'))).to be true
  end

  it 'cuts the gone rows and keeps the others and their order' do
    silos = { 'a' => {}, 'b' => { 'x' => 1 }, 'c' => {} }
    write('silos' => silos, 'doms' => {})
    expect(sut.run(['a'])).to eq []
    expect(stored['silos']).to eq('b' => { 'x' => 1 }, 'c' => {})
    expect(stored['doms']).to eq({})
    expect(JSON.parse(File.read(copy))['silos'].keys).to eq %w[a b c]
  end

  it 'keeps the other top keys when every silo row went' do
    write('silos' => { 'a' => {} }, 'doms' => { 'd' => {} })
    expect(sut.run(['a'])).to eq []
    expect(stored).to eq('silos' => {}, 'doms' => { 'd' => {} })
  end

  it 'keeps the file mode when it cuts' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    File.chmod(0o600, path)
    sut.run(['a'])
    expect(File.stat(path).mode & 0o777).to eq 0o600
  end

  it 'does not touch the roster when no dude went' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    before = File.binread(path)
    expect(sut.run([])).to eq ['dude/roster.json']
    expect(File.binread(path)).to eq before
  end

  it 'keeps a dom in the roster' do
    write('silos' => {}, 'doms' => { 'd' => {} })
    expect(sut.run([])).to eq ['dude/roster.json']
  end

  it 'names a roster that cannot move' do
    write('silos' => { 'a' => {} }, 'doms' => {})
    allow(FileUtils).to receive(:mv).and_raise(Errno::EACCES)
    expect(sut.run(['a'])).to eq ['dude/roster.json (cannot move)']
  end

  it 'names a roster that cannot be copied and does not cut it' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    allow(FileUtils).to receive(:cp).and_raise(Errno::EACCES)
    expect(sut.run(['a'])).to eq ['dude/roster.json (cannot copy)']
    expect(stored['silos'].keys).to eq %w[a b]
  end

  it 'names a roster that cannot be written and keeps it' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    allow(File).to receive(:rename).and_raise(Errno::EACCES)
    expect(sut.run(['a'])).to eq ['dude/roster.json (cannot write)']
    expect(stored['silos'].keys).to eq %w[a b]
  end

  it 'keeps a roster that is not valid JSON' do
    write('{ nope')
    expect(sut.run([])).to eq ['dude/roster.json']
    expect(sut.run(['a'])).to eq ['dude/roster.json']
  end

  it 'keeps a roster that is git tracked' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    git = double(tracked?: true)
    allow(Dude::Uninstall::GitCheck).to receive(:new).and_return(git)
    described_class.new(@home, @folder).run(['a'])
    expect(stored['silos'].keys).to eq %w[a b]
  end

  it 'names a roster that is a link and does not touch it' do
    real = File.join(@home, 'real.json')
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    File.rename(path, real)
    File.symlink(real, path)
    expect(sut.run(['a'])).to eq ['dude/roster.json (a link, not a file)']
    expect(File.symlink?(path)).to be true
  end
end
