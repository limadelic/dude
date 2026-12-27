require_relative '../../spec_helper'
require 'dude/uninstall/dom_links'
require 'tmpdir'

describe Dude::Uninstall::DomLinks do
  include RR::DSL

  around do |example|
    Dir.mktmpdir do |dir|
      @root = File.realpath(dir)
      @dom = File.join(@root, 'dom')
      @folder = File.join(@root, 'folder')
      Dir.mkdir(@dom)
      example.run
    end
  end

  let(:made) { { 'ann' => { 'label' => '~/dom/ann  🐶', 'path' => '/code' } } }
  let(:gone) { { 'ann' => { 'home' => '/h/ann', 'dom' => 'ann' } } }

  def link(name, target) = File.symlink(target, File.join(@dom, name))

  def made_links
    link('ann', '/code')
    link('ann  🐶', 'ann')
  end

  def sut(doms = made, rows = gone, names = ['ann'])
    described_class.new(@dom, @folder, doms, rows, names)
  end

  def path(name) = File.join(@dom, name)

  def moved?(name) = File.symlink?(File.join(@folder, 'dom', name))

  def here?(name) = File.symlink?(path(name))

  it 'plans both links of a dom with no staying dude' do
    made_links
    plan = sut.plan
    expect(plan.leaving).to eq ['ann']
    expect(plan.moves).to eq [['ann', 'ann'], ['ann  🐶', 'ann']]
    expect(plan.notes).to eq []
  end

  it 'moves both links and removes the empty dom folder' do
    made_links
    expect(sut.move(sut.plan)).to eq [[], []]
    expect(moved?('ann')).to be true
    expect(moved?('ann  🐶')).to be true
    expect(Dir.exist?(@dom)).to be false
  end

  it 'keeps the dom folder when a user file is in it' do
    made_links
    File.write(path('notes.txt'), 'mine')
    sut.move(sut.plan)
    expect(Dir.exist?(@dom)).to be true
  end

  it 'plans no move when the dom is not in the roster' do
    made_links
    plan = sut({}, gone, ['ann']).plan
    expect(plan.moves).to eq []
    expect(here?('ann')).to be true
  end

  it 'plans nothing when both links are missing' do
    plan = sut.plan
    expect(plan.leaving).to eq ['ann']
    expect(plan.moves).to eq []
  end

  it 'leaves the row when the dom has a path and no label' do
    link('ann', '/code')
    plan = sut({ 'ann' => { 'path' => '/code' } }).plan
    expect(plan.leaving).to eq ['ann']
    expect(plan.moves).to eq [['ann', 'ann']]
    expect(plan.notes).to eq []
  end

  it 'leaves the row when the dom has a label and no path' do
    link('ann  🐶', 'ann')
    plan = sut({ 'ann' => { 'label' => '~/dom/ann  🐶' } }).plan
    expect(plan.leaving).to eq ['ann']
    expect(plan.moves).to eq [['ann  🐶', 'ann']]
    expect(plan.notes).to eq []
  end

  it 'skips a dom with neither label nor path and names nothing' do
    link('ann', '/code')
    plan = sut({ 'ann' => {} }).plan
    expect(plan.leaving).to eq ['ann']
    expect(plan.moves).to eq []
    expect(plan.notes).to eq []
  end

  it 'keeps a dom whose dude stays and names its links' do
    made_links
    rows = gone.merge('bob' => { 'home' => '/h/bob', 'dom' => 'ann' })
    plan = sut(made, rows, []).plan
    expect(plan.leaving).to eq []
    expect(plan.notes)
      .to eq [
        "#{path('ann')} (its dudes stay)",
        "#{path('ann  🐶')} (its dudes stay)"
      ]
    expect(here?('ann')).to be true
  end

  it 'keeps every link of a dom when ann goes and bob stays' do
    made_links
    link('bob', '/h/bob')
    link('team', '/elsewhere')
    rows = gone.merge('bob' => { 'home' => '/h/bob', 'dom' => 'ann' })
    dom = sut(made, rows, ['ann'])
    dom.move(dom.plan)
    expect(['ann', 'ann  🐶', 'bob', 'team'].map { here?(_1) }).to all(be true)
  end

  it 'keeps a link whose text is not the row path and names it' do
    link('ann', '/elsewhere')
    link('ann  🐶', 'ann')
    plan = sut.plan
    expect(plan.leaving).to eq []
    expect(plan.notes).to eq ["#{path('ann')} (not made by dude)"]
    expect(plan.moves).to eq [['ann  🐶', 'ann']]
  end

  it 'keeps a link whose text is not the dom name and names it' do
    link('ann', '/code')
    link('ann  🐶', 'other')
    plan = sut.plan
    expect(plan.notes).to eq ["#{path('ann  🐶')} (not made by dude)"]
    expect(plan.leaving).to eq []
  end

  it 'keeps a dom link that is a folder and names it' do
    Dir.mkdir(path('ann'))
    expect(sut.plan.notes).to eq ["#{path('ann')} (not made by dude)"]
  end

  it 'names a link that cannot move and keeps its dom row' do
    made_links
    allow(Dude::Uninstall::Mover).to receive(:move).and_return(false)
    notes, failed = sut.move(sut.plan)
    expect(notes)
      .to eq [
        "#{path('ann')} (cannot move)",
        "#{path('ann  🐶')} (cannot move)"
      ]
    expect(failed).to eq ['ann', 'ann']
  end

  context 'with a fork of a dom' do
    let(:fork) { 'ann⑂fast' }
    let(:doms) do
      row = { 'label' => "~/dom/#{fork}", 'path' => '/code', 'parent' => 'ann' }
      made.merge(fork => row)
    end

    before do
      made_links
      link(fork, 'ann')
    end

    it 'takes the link of the fork that points to its parent' do
      plan = sut(doms).plan
      expect(plan.leaving).to eq ['ann', fork]
      expect(plan.moves.last).to eq [fork, fork]
      expect(plan.notes).to eq []
    end

    it 'keeps the parent when a dude of the fork stays' do
      rows = gone.merge('bob' => { 'home' => '/h/bob', 'dom' => fork })
      plan = sut(doms, rows).plan
      expect(plan.leaving).to eq []
      expect(plan.moves).to eq []
    end

    it 'moves the fork link to the folder and removes the dom folder' do
      dom = sut(doms)
      expect(dom.move(dom.plan)).to eq [[], []]
      expect(moved?(fork)).to be true
      expect(File.readlink(File.join(@folder, 'dom', fork))).to eq 'ann'
      expect(Dir.exist?(@dom)).to be false
    end
  end

  it 'names a link to a gone dude home and keeps it' do
    link('bob', '/h/ann')
    expect(sut.plan.notes).to eq ["#{path('bob')} (points to a gone dude home)"]
    expect(here?('bob')).to be true
  end

  it 'names a link to a gone dude home by its real path' do
    real = File.join(@root, 'ann-real')
    Dir.mkdir(real)
    alias_path = File.join(@root, 'alias')
    File.symlink(real, alias_path)
    link('bob', real)
    rows = { 'ann' => { 'home' => alias_path } }
    expect(sut(made, rows, ['ann']).plan.notes)
      .to eq [
        "#{path('bob')} (points to a gone dude home)"
      ]
  end

  context 'with a home that has moved' do
    let(:gone) { { 'ann' => { 'home' => "#{@root}/ann" } } }
    let(:notes) { ["#{path('bob')} (points to a gone dude home)"] }

    context 'with a relative link' do
      before { link('bob', '../ann') }

      it('names it') { expect(sut.plan.notes).to eq(notes) }
    end

    context 'with a link through another link' do
      before do
        link('alias', '..')
        link('bob', "#{path('alias')}/ann")
      end

      it('names it') { expect(sut.plan.notes).to eq(notes) }
    end
  end

  context 'with a link to a stayed dude home' do
    let(:rows) { gone.merge('bob' => { 'home' => '/h/bob' }) }
    let(:roster) { Object.new }
    let(:notes) { ["#{path('bob')} (its dude stays)"] }

    before do
      link('bob', '/h/bob')
      stub(roster).stop([], []) { nil }
      stub(roster).run([], []) { [] }
      dont_allow(Dude::Uninstall::Mover).move
      dont_allow(File).delete
    end

    it 'only names it' do
      expect(sut(made, rows, []).sweep(roster, [])).to eq(notes)
    end
  end

  it 'names a link to a stayed home by its real path' do
    real = File.join(@root, 'bob-real')
    Dir.mkdir(real)
    alias_path = File.join(@root, 'alias')
    File.symlink(real, alias_path)
    link('bob', real)
    rows = gone.merge('bob' => { 'home' => alias_path })
    expect(
      sut(
        made, rows,
        ['ann']
      ).plan.notes
    ).to eq ["#{path('bob')} (its dude stays)"]
  end

  it 'names a link to a home that both a gone and a stayed row point to' do
    link('bob', '/h/bob')
    rows = { 'ann' => { 'home' => '/h/bob' }, 'bob' => { 'home' => '/h/bob' } }
    expect(
      sut(
        made, rows,
        ['ann']
      ).plan.notes
    ).to eq ["#{path('bob')} (its dude stays)"]
    expect(here?('bob')).to be true
  end

  it 'does not name a link to anything else' do
    link('mine', '/elsewhere')
    expect(sut.plan.notes).to eq []
    expect(here?('mine')).to be true
  end

  it 'does not name a link whose home is missing' do
    link('ghost', '/nowhere')
    rows = { 'ann' => { 'home' => '/nowhere-else' } }
    expect(sut(made, rows, ['ann']).plan.notes).to eq []
  end

  it 'keeps each dom and names the dom folder that it cannot read' do
    made_links
    File.chmod(0o000, @dom)
    plan = sut.plan
    expect(plan.notes).to eq ["#{@dom} (cannot read)"]
    expect(plan.leaving).to eq []
  ensure
    File.chmod(0o755, @dom)
  end

  it 'does nothing when there is no dom folder' do
    Dir.rmdir(@dom)
    plan = sut.plan
    expect(plan.notes).to eq []
    expect(plan.moves).to eq []
  end
end
