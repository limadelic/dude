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

  def write(data)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, data.is_a?(String) ? data : JSON.generate(data))
  end

  it 'has no rows when there is no roster' do
    expect(sut.rows).to eq({})
  end

  it 'has no rows when the roster is not valid JSON' do
    write('{ nope')
    expect(sut.rows).to be_nil
  end

  it 'moves the roster when every silo row went' do
    write('silos' => { 'a' => { 'home' => '/x' } }, 'doms' => {})
    expect(sut.run(['a'])).to eq []
    expect(File.exist?(path)).to be false
    expect(File.exist?(File.join(@folder, 'dude/roster.json'))).to be true
  end

  it 'keeps the whole roster when one row stays' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    expect(sut.run(['a'])).to eq ['dude/roster.json']
    expect(File.exist?(path)).to be true
  end

  it 'keeps the roster when a dom is in it' do
    write('silos' => {}, 'doms' => { 'd' => {} })
    expect(sut.run([])).to eq ['dude/roster.json']
  end

  it 'has no rows when silos is not a hash' do
    write('silos' => [1], 'doms' => {})
    expect(sut.rows).to be_nil
  end

  it 'names a roster that cannot move' do
    write('silos' => { 'a' => {} }, 'doms' => {})
    allow(FileUtils).to receive(:mv).and_raise(Errno::EACCES)
    expect(sut.run(['a'])).to eq ['dude/roster.json (cannot move)']
  end

  it 'keeps a roster that is not valid JSON' do
    write('{ nope')
    expect(sut.run([])).to eq ['dude/roster.json']
  end
end
