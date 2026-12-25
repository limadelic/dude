require_relative '../../spec_helper'
require 'dude/uninstall/parked'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::Parked do
  around do |example|
    Dir.mktmpdir do |dir|
      @home = File.join(File.realpath(dir), '.claude')
      @folder = File.join(File.realpath(dir), 'folder')
      FileUtils.mkdir_p(File.join(@home, 'dude'))
      example.run
    end
  end

  def write_off(data)
    File.write(File.join(@home, 'dude/off.json'), JSON.generate(data))
  end

  def job_file(job, name)
    dir = File.join(@home, 'dude/off', job)
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, name), 'x')
  end

  def run_parked(names = ['ann'])
    described_class.new(@home, @folder, names).run
  end

  it 'moves off.json and the files of each parked job when every dude went' do
    write_off('ann' => { 'job' => 'j1' })
    job_file('j1', 'a.txt')
    expect(run_parked).to eq []
    expect(File.exist?(File.join(@home, 'dude/off.json'))).to be false
    expect(File.read(File.join(@folder, 'dude/off/j1/a.txt'))).to eq 'x'
    expect(Dir.exist?(File.join(@home, 'dude/off/j1'))).to be false
  end

  it 'keeps a file in the off folder that no entry owns' do
    write_off('ann' => { 'job' => 'j1' })
    job_file('j9', 'z.txt')
    run_parked
    expect(File.exist?(File.join(@home, 'dude/off/j9/z.txt'))).to be true
  end

  it 'names a file that cannot move' do
    write_off('ann' => { 'job' => 'j1' })
    job_file('j1', 'a.txt')
    allow(FileUtils).to receive(:mv).and_raise(Errno::EACCES)
    expect(run_parked).to eq ['dude/off/j1/a.txt (cannot move)']
  end

  it 'keeps off.json when a parked dude stays' do
    write_off('ann' => {}, 'bob' => {})
    run_parked
    expect(File.exist?(File.join(@home, 'dude/off.json'))).to be true
  end

  it 'keeps an empty off.json' do
    write_off({})
    run_parked([])
    expect(File.exist?(File.join(@home, 'dude/off.json'))).to be true
  end
end
