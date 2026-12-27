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

  it 'cuts the gone rows and the leaving doms in one write' do
    dudes = { 'a' => {}, 'b' => { 'x' => 1 }, 'c' => {} }
    write('silos' => dudes, 'doms' => { 'd' => {}, 'e' => {} })
    expect(sut.stop(['a'], ['d'])).to be_nil
    expect(sut.run(['a'], ['d'])).to eq []
    expect(stored)
      .to eq(
        'silos' => { 'b' => { 'x' => 1 }, 'c' => {} }, 'doms' => { 'e' => {} }
      )
    expect(JSON.parse(File.read(copy))['silos'].keys).to eq %w[a b c]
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

  it 'keeps a roster that is git tracked' do
    write('silos' => { 'a' => {}, 'b' => {} }, 'doms' => {})
    git = double(tracked?: true)
    allow(Dude::Uninstall::GitCheck).to receive(:new).and_return(git)
    tracked = described_class.new(@home, @folder)
    expect(tracked.stop(['a'], [])).to eq ['dude/roster.json']
  end

  it 'keeps a roster whose silos is not a hash' do
    write('silos' => [1], 'doms' => {})
    expect(sut.stop(['a'], [])).to eq ['dude/roster.json']
  end

  it 'has nothing to stop on when there is no roster' do
    expect(sut.stop(['a'], [])).to eq []
  end
end
