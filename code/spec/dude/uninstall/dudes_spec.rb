require_relative '../../spec_helper'
require 'dude/uninstall/dudes'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall::Dudes do
  around do |example|
    Dir.mktmpdir do |dir|
      @root = File.realpath(dir)
      @home = File.join(@root, '.claude')
      @folder = File.join(@root, 'folder')
      @dom = File.join(@root, 'dom')
      FileUtils.mkdir_p(@dom)
      example.run
    end
  end

  def home(name)
    File.join(@home, 'dudes', name).tap do |path|
      FileUtils.mkdir_p(path)
      File.write(File.join(path, 'CLAUDE.md'), "You are #{name}.\n")
      File.write(File.join(path, 'CLAUDE.local.md'), "# #{name}\n")
    end
  end

  def roster(dudes)
    raw_roster(JSON.generate('silos' => dudes, 'doms' => {}))
  end

  def raw_roster(text)
    FileUtils.mkdir_p(File.join(@home, 'dude'))
    File.write(File.join(@home, 'dude/roster.json'), text)
  end

  def run_dudes
    notes = []
    described_class.new(@home, @folder, @dom, notes).run
    notes
  end

  def live(rows) = allow(described_class).to receive(:live).and_return(rows)

  before { live([]) }

  it 'moves a dude home and its row goes with the roster' do
    roster('ann' => { 'id' => 's1', 'home' => home('ann') })
    expect(run_dudes).to eq []
    claude = File.join(@folder, 'dudes/ann/CLAUDE.md')
    expect(File.read(claude)).to eq "You are ann.\n"
    expect(Dir.exist?(File.join(@home, 'dudes/ann'))).to be false
    expect(File.exist?(File.join(@home, 'dude/roster.json'))).to be false
  end

  def fig_home(name)
    path = File.join(@home, 'dudes', name)
    FileUtils.mkdir_p(path)
    Dude::Dudes::Home.files(name, 'fig').each { File.write(File.join(path, _1), _2) }
    path
  end

  it 'moves a fork with no dom home of its parent dom' do
    path = fig_home('wren ⑂ tern')
    roster(
      'wren' => { 'dom' => 'fig', 'home' => fig_home('wren') },
      'wren ⑂ tern' => { 'parent' => 'wren', 'fork' => 'tern', 'home' => path }
    )
    expect(run_dudes).to eq []
    claude = File.join(@folder, 'dudes/wren ⑂ tern/CLAUDE.md')
    expect(File.exist?(claude)).to be true
  end

  it 'keeps a fork home with user lines and the dude text of its dom' do
    path = File.join(@home, 'dudes', 'wren ⑂ tern')
    FileUtils.mkdir_p(path)
    Dude::Dudes::Home.files('wren ⑂ tern', 'fig').each { File.write(File.join(path, _1), _2) }
    File.write(File.join(path, 'CLAUDE.local.md'), "# wren ⑂ tern\nmine\n")
    roster(
      'wren' => { 'dom' => 'fig' },
      'wren ⑂ tern' => { 'parent' => 'wren', 'fork' => 'tern', 'home' => path }
    )
    expect(run_dudes).to include("#{path} (has your own text)")
    local = File.join(path, 'CLAUDE.local.md')
    expect(File.read(local)).to eq "# wren ⑂ tern\nmine\n"
  end

  it 'keeps a dude home with the user files in it and names it' do
    path = home('ann')
    File.write(File.join(path, 'notes.txt'), 'mine')
    roster('ann' => { 'home' => path })
    expect(run_dudes).to include("#{path} (has your own text)")
    expect(File.read(File.join(path, 'notes.txt'))).to eq 'mine'
  end

  it 'keeps a dude home with an edited local and names it' do
    path = home('ann')
    File.write(File.join(path, 'CLAUDE.local.md'), "# ann\nmine\n")
    roster('ann' => { 'home' => path })
    expect(run_dudes).to include("#{path} (has your own text)")
  end

  it 'keeps a dude that runs now, its row and the roster' do
    live([{ 'name' => 'ann', 'state' => 'running' }])
    roster('ann' => { 'home' => home('ann') })
    expect(run_dudes).to include("#{@home}/dudes/ann (runs now)")
    expect(Dir.exist?(File.join(@home, 'dudes/ann'))).to be true
    expect(File.exist?(File.join(@home, 'dude/roster.json'))).to be true
  end

  it 'keeps a dude whose session id is the id of its roster row' do
    live([{ 'name' => 'zed', 'state' => 'idle', 'sessionId' => 's1' }])
    roster('ann' => { 'id' => 's1', 'home' => home('ann') })
    expect(run_dudes).to include("#{@home}/dudes/ann (runs now)")
  end

  it 'keeps a dude whose session has a cwd inside its home' do
    cwd = File.join(@home, 'dudes/ann/sub')
    live([{ 'name' => 'zed', 'state' => 'idle', 'cwd' => cwd }])
    roster('ann' => { 'home' => home('ann') })
    expect(run_dudes).to include("#{@home}/dudes/ann (runs now)")
  end

  it 'does not keep a dude whose only match is stopped' do
    live([{ 'name' => 'ann', 'state' => 'stopped' }])
    roster('ann' => { 'home' => home('ann') })
    expect(run_dudes).to eq []
  end

  it 'keeps the homes when claude agents cannot run' do
    live(nil)
    roster('ann' => { 'home' => home('ann') })
    note = "#{@home}/dudes/ann (claude agents cannot run)"
    expect(run_dudes).to include(note)
  end

  it 'counts a claude that exits non-zero as cannot run' do
    bin = File.join(@root, 'bin')
    FileUtils.mkdir_p(bin)
    claude = File.join(bin, 'claude')
    File.write(claude, "#!/bin/sh\necho '[]'\nexit 1\n")
    File.chmod(0o755, claude)
    allow(described_class).to receive(:live).and_call_original
    roster('ann' => { 'home' => home('ann') })
    old_path = ENV.fetch('PATH')
    ENV['PATH'] = "#{bin}:#{old_path}"
    note = "#{@home}/dudes/ann (claude agents cannot run)"
    expect(run_dudes).to include(note)
  ensure
    ENV['PATH'] = old_path
  end

  it 'keeps an old silos home and names it' do
    path = File.join(@home, 'silos/ann')
    FileUtils.mkdir_p(path)
    roster('ann' => { 'home' => path })
    expect(run_dudes).to include("#{path} (not a .claude/dudes home)")
    expect(Dir.exist?(path)).to be true
  end

  it 'keeps a home that is a link and names it' do
    real = File.join(@root, 'elsewhere')
    FileUtils.mkdir_p(real)
    FileUtils.mkdir_p(File.join(@home, 'dudes'))
    link = File.join(@home, 'dudes/ann')
    File.symlink(real, link)
    roster('ann' => { 'home' => link })
    expect(run_dudes).to include("#{link} (a link, not a folder)")
  end

  it 'keeps a dudes folder that is a link and names it' do
    real = File.join(@root, 'elsewhere')
    path = File.join(real, 'ann')
    FileUtils.mkdir_p(path)
    FileUtils.mkdir_p(@home)
    File.symlink(real, File.join(@home, 'dudes'))
    roster('ann' => { 'home' => File.join(@home, 'dudes/ann') })
    expect(run_dudes).to include('dudes')
    expect(Dir.exist?(path)).to be true
  end

  it 'keeps a user folder in the dudes folder that has no row and names it' do
    home('mine')
    roster('ann' => { 'home' => home('ann') })
    expect(run_dudes).to include 'dudes/mine'
  end

  it 'keeps a user folder in the dudes folder with its file bytes' do
    home('mine')
    File.write(File.join(@home, 'dudes/mine/notes.txt'), 'mine')
    roster('ann' => { 'home' => home('ann') })
    run_dudes
    expect(File.read(File.join(@home, 'dudes/mine/notes.txt'))).to eq 'mine'
  end

  it 'names a silos folder with no row' do
    FileUtils.mkdir_p(File.join(@home, 'silos/old'))
    expect(run_dudes).to include 'silos/old'
  end

  it 'counts a row whose home is gone as gone, so the roster goes' do
    roster('ann' => { 'home' => File.join(@home, 'dudes/ann') })
    expect(run_dudes).to eq []
    expect(File.exist?(File.join(@home, 'dude/roster.json'))).to be false
  end

  it 'keeps the roster and names it when dudes is not a hash' do
    home('ann')
    raw_roster('{"silos":[1]}')
    expect(run_dudes).to include 'dude/roster.json'
    expect(Dir.exist?(File.join(@home, 'dudes/ann'))).to be true
  end

  it 'keeps the roster and names it when it cannot be read' do
    home('ann')
    raw_roster('{ nope')
    expect(run_dudes).to include 'dude/roster.json'
    expect(Dir.exist?(File.join(@home, 'dudes/ann'))).to be true
  end

  it 'names a home that cannot move and keeps its row' do
    path = home('ann')
    roster('ann' => { 'home' => path })
    allow(FileUtils).to receive(:mv).and_raise(Errno::EACCES)
    expect(run_dudes).to include("#{path} (cannot move)", 'dude/roster.json')
  end

  it 'takes the dom links of a dom whose dude goes' do
    path = home('ann')
    dudes = { 'ann' => { 'id' => 's1', 'home' => path } }
    doms = { 'ann' => { 'label' => '~/dom/ann  🐶', 'path' => '/code' } }
    raw_roster(JSON.generate('silos' => dudes, 'doms' => doms))
    File.symlink('/code', File.join(@dom, 'ann'))
    File.symlink('ann', File.join(@dom, 'ann  🐶'))
    run_dudes
    expect(File.symlink?(File.join(@folder, 'dom/ann'))).to be true
    expect(File.symlink?(File.join(@folder, 'dom/ann  🐶'))).to be true
  end

  it 'keeps a dom link to a gone home that has no dom row and names it' do
    path = home('ann')
    roster('ann' => { 'id' => 's1', 'home' => path })
    link = File.join(@dom, 'ann')
    File.symlink(path, link)
    note = "#{link} (points to a gone dude home)"
    expect(run_dudes).to include note
    expect(File.symlink?(link)).to be true
  end

  it 'does not call claude when there are no rows' do
    expect(described_class).not_to receive(:live)
    run_dudes
  end
  it 'keeps a user file in the dudes folder and names it' do
    FileUtils.mkdir_p(File.join(@home, 'dudes'))
    File.write(File.join(@home, 'dudes/notes.json'), '[]')
    roster('ann' => { 'home' => home('ann') })
    expect(run_dudes).to include 'dudes/notes.json'
    expect(File.exist?(File.join(@home, 'dudes/notes.json'))).to be true
  end

  it 'keeps a dude whose cwd reaches its home through a symlink' do
    alias_root = File.join(@root, 'alias')
    File.symlink(@root, alias_root)
    cwd = File.join(alias_root, '.claude/dudes/ann')
    live([{ 'name' => 'zed', 'state' => 'idle', 'cwd' => cwd }])
    roster('ann' => { 'home' => home('ann') })
    expect(run_dudes).to include("#{@home}/dudes/ann (runs now)")
  end

  it 'does not keep a dude for a cwd in another home that starts the same' do
    cwd = File.join(@home, 'dudes/ann2')
    live([{ 'name' => 'zed', 'state' => 'idle', 'cwd' => cwd }])
    roster('ann' => { 'home' => home('ann') })
    expect(run_dudes).to eq []
  end

  it 'keeps a dude whose roster id is the id of a live row' do
    row = { 'name' => 'zed', 'state' => 'idle', 'id' => 's1' }
    live([row.merge('sessionId' => 'other')])
    roster('ann' => { 'id' => 's1', 'home' => home('ann') })
    expect(run_dudes).to include("#{@home}/dudes/ann (runs now)")
  end

  it 'names a git tracked home with the git check reason' do
    path = home('ann')
    roster('ann' => { 'home' => path })
    git = double(tracked?: true)
    allow(Dude::Uninstall::GitCheck).to receive(:new).and_return(git)
    expect(run_dudes)
      .to include("#{path} (#{Dude::Uninstall::GitCheck::REASON})")
  end

  it 'cuts the gone row and keeps the other top keys' do
    path = home('ann')
    dudes = { 'ann' => { 'home' => path } }
    raw_roster(JSON.generate('silos' => dudes, 'version' => 2))
    expect(run_dudes).to eq []
    expect(Dir.exist?(File.join(@folder, 'dudes/ann'))).to be true
    data = JSON.parse(File.read(File.join(@home, 'dude/roster.json')))
    expect(data).to eq('silos' => {}, 'doms' => {}, 'version' => 2)
  end

  it 'names a dom link that reaches a gone home by a relative path' do
    path = home('ann')
    link = File.join(@dom, 'ann')
    File.symlink(File.join('..', '.claude', 'dudes', 'ann'), link)
    roster('ann' => { 'home' => path })
    note = "#{link} (points to a gone dude home)"
    expect(run_dudes).to include note
    expect(File.symlink?(link)).to be true
  end

  it 'names a dom link that reaches a gone home through a symlink path' do
    alias_root = File.join(@root, 'alias')
    File.symlink(@root, alias_root)
    link = File.join(@dom, 'ann')
    File.symlink(File.join(alias_root, '.claude/dudes/ann'), link)
    roster('ann' => { 'home' => home('ann') })
    note = "#{link} (points to a gone dude home)"
    expect(run_dudes).to include note
    expect(File.symlink?(link)).to be true
  end

  it 'keeps the roster bytes when no dude goes' do
    roster('ann' => { 'home' => home('ann') }, 'bob' => { 'home' => '' })
    before = File.binread(File.join(@home, 'dude/roster.json'))
    live([{ 'name' => 'ann', 'state' => 'running' }])
    run_dudes
    expect(File.binread(File.join(@home, 'dude/roster.json'))).to eq before
  end

  it 'names a link to a home that stays' do
    roster(
      'ann' => { 'home' => home('ann') },
      'bob' => { 'home' => home('bob') }
    )
    File.symlink(File.join(@home, 'dudes/bob'), File.join(@dom, 'bob'))
    live([{ 'name' => 'bob', 'state' => 'running' }])
    expect(run_dudes).to include("#{File.join(@dom, 'bob')} (its dude stays)")
    expect(File.symlink?(File.join(@dom, 'bob'))).to be true
  end

  it 'names a link to a stayed home when one dude goes' do
    roster(
      'ann' => { 'home' => home('ann') },
      'bob' => { 'home' => home('bob') }
    )
    File.symlink(File.join(@home, 'dudes/bob'), File.join(@dom, 'bob'))
    File.write(File.join(@home, 'dudes/bob/notes.txt'), 'mine')
    expect(run_dudes)
      .to include(
        "#{File.join(@dom, 'bob')} (its dude stays)",
        "#{File.join(@home, 'dudes/bob')} (has your own text)"
      )
  end

  it 'goes with two rows that share a missing home, with no crash' do
    path = File.join(@home, 'dudes/ann')
    roster('ann' => { 'home' => path }, 'bob' => { 'home' => path })
    expect(run_dudes).to eq []
    expect(File.exist?(File.join(@home, 'dude/roster.json'))).to be false
  end
end
