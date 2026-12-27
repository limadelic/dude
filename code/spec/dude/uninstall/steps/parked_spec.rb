require_relative '../../../spec_helper'
require 'dude/uninstall/steps/parked'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::Steps::Parked do
  include RR::DSL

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

  it 'moves off.json when every dude went' do
    write_off('ann' => { 'job' => 'j1' })
    expect(run_parked).to eq []
    expect(File.exist?(File.join(@home, 'dude/off.json'))).to be false
    expect(File.exist?(File.join(@folder, 'dude/off.json'))).to be true
  end

  it 'keeps the files of a job folder and names the folder once' do
    write_off('ann' => { 'job' => 'j1' })
    job_file('j1', 'notes.txt')
    job_file('j1', 'more.txt')
    expect(run_parked).to eq ['dude/off/j1 (session files)']
    expect(File.read(File.join(@home, 'dude/off/j1/notes.txt'))).to eq 'x'
    expect(File.exist?(File.join(@folder, 'dude/off/j1'))).to be false
  end

  it 'names a job folder that no entry owns' do
    write_off('ann' => { 'job' => 'j1' })
    job_file('j9', 'z.txt')
    expect(run_parked).to eq ['dude/off/j9 (session files)']
    expect(File.exist?(File.join(@home, 'dude/off/j9/z.txt'))).to be true
  end

  it 'removes an empty job folder and the off folder when empty' do
    write_off('ann' => { 'job' => 'j1' })
    FileUtils.mkdir_p(File.join(@home, 'dude/off/j1'))
    expect(run_parked).to eq []
    expect(Dir.exist?(File.join(@home, 'dude/off'))).to be false
  end

  it 'moves nothing outside the off folder for a job that climbs out' do
    write_off('ann' => { 'job' => '../../..' })
    File.write(File.join(@home, 'dude/notes.txt'), 'mine')
    expect(run_parked).to eq []
    expect(File.read(File.join(@home, 'dude/notes.txt'))).to eq 'mine'
  end

  it 'names off.json when it cannot move' do
    write_off('ann' => { 'job' => 'j1' })
    allow(FileUtils).to receive(:mv).and_raise(Errno::EACCES)
    expect(run_parked).to eq ['dude/off.json (cannot move)']
  end

  it 'keeps off.json when a parked dude stays' do
    write_off('ann' => {}, 'bob' => {})
    run_parked
    expect(File.exist?(File.join(@home, 'dude/off.json'))).to be true
  end

  context 'with an off.json of the user' do
    before do
      write_off('mine' => 1)
      dont_allow(Dude::Uninstall::Mover).move
    end

    it('leaves it, with no note') { expect(run_parked([])).to eq [] }
  end

  it 'keeps an empty off.json' do
    write_off({})
    run_parked([])
    expect(File.exist?(File.join(@home, 'dude/off.json'))).to be true
  end
end
