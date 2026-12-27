require_relative '../../spec_helper'
require 'dude/uninstall/job_orders'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::JobOrders do
  include RR::DSL

  around do |example|
    Dir.mktmpdir do |dir|
      @home = File.join(File.realpath(dir), '.claude')
      @folder = File.join(File.realpath(dir), 'folder')
      example.run
    end
  end

  let(:git) { Object.new.tap { stub(_1).tracked? { false } } }
  let(:notes) { described_class.new(@home, @folder, ['sess-a']).run }

  before { stub(Dude::Uninstall::GitCheck).new { git } }

  def job(id, session)
    dir = File.join(@home, 'jobs', id)
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, 'state.json'), state(session))
    File.write(File.join(dir, 'order'), '2')
    dir
  end

  def state(session) = JSON.generate('sessionId' => session)

  it 'moves the order of a job of a gone dude' do
    job('j1', 'sess-a')
    described_class.new(@home, @folder, ['sess-a']).run
    expect(File.exist?(File.join(@home, 'jobs/j1/order'))).to be false
    expect(File.read(File.join(@folder, 'jobs/j1/order'))).to eq '2'
  end

  it 'keeps the order of a job of another dude' do
    job('j2', 'sess-b')
    described_class.new(@home, @folder, ['sess-a']).run
    expect(File.exist?(File.join(@home, 'jobs/j2/order'))).to be true
  end

  it 'names the order of a gone job that cannot move' do
    job('j1', 'sess-a')
    stub(FileUtils).mv { raise Errno::EACCES }
    expect(notes).to eq ['jobs/j1/order (cannot move)']
  end

  context 'with a state that cannot be read' do
    let(:state_path) { File.join(@home, 'jobs/j1/state.json') }

    before do
      job('j1', 'sess-a')
      stub(JSON).load_file(state_path) { raise Errno::EACCES }
    end

    it('skips a job whose state cannot be read') { expect(notes).to eq [] }
  end

  it 'skips a job whose state is not JSON' do
    FileUtils.mkdir_p(File.join(@home, 'jobs/j3'))
    File.write(File.join(@home, 'jobs/j3/state.json'), '{ nope')
    run = -> { described_class.new(@home, @folder, ['sess-a']).run }
    expect(run).not_to raise_error
  end

  it 'skips a job whose state is a list' do
    dir = File.join(@home, 'jobs/j6')
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, 'state.json'), '[1]')
    File.write(File.join(dir, 'order'), '2')
    expect(notes).to eq []
  end

  it 'skips a job with no order' do
    dir = File.join(@home, 'jobs/j5')
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, 'state.json'), state('sess-a'))
    expect(notes).to eq []
  end

  context 'with an order that git tracks' do
    let(:git) { Object.new.tap { stub(_1).tracked? { true } } }

    before { job('j1', 'sess-a') }

    it('names the order that git tracks') { expect(notes).to eq ['jobs/j1/order (git tracks it or cannot check it)'] }
  end
end
