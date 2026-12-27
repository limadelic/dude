require_relative '../../spec_helper'
require 'dude/uninstall/roster_file'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::RosterFile do
  include RR::DSL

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
  let(:git) { Object.new.tap { stub(_1).tracked? { false } } }

  before { stub(Dude::Uninstall::GitCheck).new { git } }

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

  it 'has no rows when dudes is not a hash' do
    write('silos' => [1], 'doms' => {})
    expect(sut.rows).to be_nil
  end

  it 'has no doms when doms is not a hash' do
    write('silos' => {}, 'doms' => [1])
    expect(sut.doms).to eq({})
  end

  it 'has the doms and skips a dom that is not a hash' do
    write('silos' => {}, 'doms' => { 'd' => { 'path' => '/p' }, 'e' => 1 })
    expect(sut.doms).to eq('d' => { 'path' => '/p' })
  end

  it 'moves the roster when every dude row and dom row went' do
    write('silos' => { 'a' => { 'home' => '/x' } }, 'doms' => { 'd' => {} })
    expect(sut.stop(['a'], ['d'])).to be_nil
    expect(sut.run(['a'], ['d'])).to eq []
    expect(File.exist?(path)).to be false
    expect(File.exist?(copy)).to be true
  end

  it 'moves a roster with only doms when those doms went' do
    write('silos' => {}, 'doms' => { 'd' => {} })
    expect(sut.run([], ['d'])).to eq []
    expect(File.exist?(path)).to be false
  end

  it 'moves a roster when another key is an empty hash' do
    write('silos' => { 'a' => {} }, 'doms' => {}, 'x' => {})
    expect(sut.run(['a'], [])).to eq []
    expect(File.exist?(path)).to be false
  end

  it 'has the rows of the roster' do
    write('silos' => { 'a' => {} }, 'doms' => {})
    expect(sut.rows).to eq('a' => {})
  end

  it 'has no rows when the roster is a list' do
    write('[1]')
    expect(sut.rows).to be_nil
  end

  it 'has no rows when the roster is a folder' do
    FileUtils.mkdir_p(path)
    expect(sut.rows).to be_nil
  end

  context 'with rows that went and rows that stay' do
    let(:dudes) { { 'a' => {}, 'b' => { 'x' => 1 }, 'c' => {} } }
    let(:left) { { 'silos' => dudes.except('a'), 'doms' => { 'e' => {} } } }
    let(:cut) { [sut.stop(['a'], ['d']), sut.run(['a'], ['d'])] }

    before do
      write('silos' => dudes, 'doms' => { 'd' => {}, 'e' => {} })
      cut
    end

    it('has no note') { expect(cut).to eq([nil, []]) }

    it('cuts what went in one write') { expect(stored).to eq(left) }

    it 'has a copy of each row' do
      expect(JSON.load_file(copy)['silos']).to eq(dudes)
    end
  end

  it 'keeps the other top keys when every row went' do
    write('silos' => { 'a' => {} }, 'doms' => { 'd' => {} }, 'x' => 'keep')
    expect(sut.run(['a'], ['d'])).to eq []
    expect(stored).to eq('silos' => {}, 'doms' => {}, 'x' => 'keep')
  end

  it 'cuts the row and keeps a dom that stays' do
    write('silos' => { 'a' => {} }, 'doms' => { 'd' => {} })
    expect(sut.run(['a'], [])).to eq []
    expect(stored).to eq('silos' => {}, 'doms' => { 'd' => {} })
  end

  it 'keeps the file mode when it cuts' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    File.chmod(0o600, path)
    sut.run(['a'], [])
    expect(File.stat(path).mode & 0o777).to eq 0o600
  end

  it 'does not touch the roster when nothing went' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => { 'd' => {} })
    before = File.binread(path)
    expect(sut.stop([], [])).to eq ['dude/roster.json']
    expect(File.binread(path)).to eq before
  end

  it 'keeps a dom in the roster when nothing went' do
    write('silos' => {}, 'doms' => { 'd' => {} })
    expect(sut.stop([], [])).to eq ['dude/roster.json']
  end

  it 'names a roster that cannot move' do
    write('silos' => { 'a' => {} }, 'doms' => {})
    allow(FileUtils).to receive(:mv).and_raise(Errno::EACCES)
    expect(sut.run(['a'], [])).to eq ['dude/roster.json (cannot move)']
  end

  it 'names a roster that cannot be copied and does not cut it' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    allow(FileUtils).to receive(:cp).and_raise(Errno::EACCES)
    expect(sut.stop(['a'], [])).to eq ['dude/roster.json (cannot copy)']
    expect(File.exist?(path)).to be true
  end

  it 'names a roster that is a link and does not read it' do
    target = File.join(@home, 'elsewhere.json')
    write('silos' => { 'a' => {} }, 'doms' => {})
    FileUtils.mv(path, target)
    File.symlink(target, path)
    expect(sut.stop(['a'], [])).to eq ['dude/roster.json (a link, not a file)']
  end

  context 'with a roster that cannot be read' do
    before do
      write('{ nope')
      dont_allow(Dude::Uninstall::Mover).move
      dont_allow(Dude::Settings::SettingsFile).new
    end

    it 'only names it' do
      expect(sut.stop(['a'], [])).to eq(['dude/roster.json'])
    end
  end

  it 'keeps a roster whose silos is not a hash' do
    write('silos' => [1], 'doms' => {})
    expect(sut.stop(['a'], [])).to eq ['dude/roster.json']
  end

  it 'has nothing to stop on when there is no roster' do
    expect(sut.stop(['a'], [])).to eq []
  end

  it 'makes the copy only when stop is called' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    expect(sut.run(['a'], [])).to eq []
    expect(File.exist?(copy)).to be false
  end

  it 'names a roster that cannot be written and keeps it' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    expect(sut.stop(['a'], [])).to be_nil
    allow(File).to receive(:rename).and_raise(Errno::EACCES)
    expect(sut.run(['a'], [])).to eq ['dude/roster.json (cannot write)']
    expect(stored['silos'].keys).to eq %w[a b]
  end

  context 'with a roster that git tracks' do
    let(:git) { Object.new.tap { stub(_1).tracked? { true } } }

    before { write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {}) }

    it('keeps a roster that is git tracked') { expect(sut.stop(['a'], [])).to eq ['dude/roster.json'] }
  end
end
