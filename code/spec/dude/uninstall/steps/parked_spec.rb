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

  it 'keeps an empty off.json' do
    write_off({})
    run_parked([])
    expect(File.exist?(File.join(@home, 'dude/off.json'))).to be true
  end

  context 'with the disk from outside' do
    let(:sut) { described_class.new('/h', '/f', names, files, dirs) }
    let(:names) { ['ann'] }
    let(:files) { Object.new }
    let(:dirs) { Object.new }
    let(:git) { Object.new }
    let(:text) { '{"ann":{}}' }
    let(:tracked) { false }
    let(:off) { '/h/dude/off' }
    let(:job) { '/h/dude/off/j1' }
    let(:folders) { [] }
    let(:links) { [] }

    before do
      stub(Dude::Uninstall::GitCheck).new { git }
      stub(git).tracked?('/h/dude/off.json') { tracked }
      stub(files).read('/h/dude/off.json', encoding: 'UTF-8') { text }
      stub(files).directory? { folders.include?(_1) }
      stub(files).symlink? { links.include?(_1) }
    end

    before { dont_allow(Dude::Uninstall::Mover).move }

    context 'with an off.json of the user' do
      let(:names) { [] }
      let(:text) { '{"mine":1}' }

      it('leaves it, with no note') { expect(sut.run).to eq [] }
    end

    context 'with an off.json that git tracks' do
      let(:tracked) { true }

      it('leaves it, with no note') { expect(sut.run).to eq [] }
    end

    context 'with an off.json that is not JSON' do
      let(:text) { 'my notes' }

      it('leaves it, with no note') { expect(sut.run).to eq [] }
    end

    context 'with no off.json' do
      let(:text) { raise Errno::ENOENT }

      it('names nothing') { expect(sut.run).to eq [] }
    end

    context 'with an off folder' do
      let(:text) { '{}' }
      let(:folders) { [off, job] }
      let(:empty) { [] }
      let(:note) { ['dude/off/j1 (session files)'] }

      before do
        stub(dirs).children(off) { ['j1'] }
        stub(dirs).empty? { empty.include?(_1) }
        dont_allow(dirs).rmdir
      end

      it('keeps a job with files, named once') { expect(sut.run).to eq note }

      context 'with a file in the job folder' do
        before { stub(dirs).children(job) { ['notes.txt'] } }

        it('keeps the files of a job folder') { expect(sut.run).to eq note }
      end

      context 'with a link to an empty folder' do
        let(:links) { [job] }
        let(:empty) { [job] }

        it('keeps the link') { expect(sut.run).to eq note }
      end

      context 'when it is a link' do
        let(:links) { [off] }

        it('does not look in it') { expect(sut.run).to eq [] }
      end
    end
  end
end
