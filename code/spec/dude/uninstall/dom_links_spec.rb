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

  def swept(dom = sut) = dom.plan.tap { dom.move(_1) }.notes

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

  context 'with bob who stays in the dom of ann' do
    let(:rows) { gone.merge('bob' => { 'home' => '/h/bob', 'dom' => 'ann' }) }
    let(:notes) { ['ann', 'ann  🐶'].map { "#{path(_1)} (its dudes stay)" } }

    before { made_links }

    it 'keeps the dom and names its links' do
      expect(sut(made, rows, []).plan.to_a).to eq([[], [], notes])
    end

    context 'with other links in the folder' do
      let(:links) { ['ann', 'ann  🐶', 'bob', 'team'] }

      before do
        link('bob', '/h/bob')
        link('team', '/elsewhere')
        swept(sut(made, rows))
      end

      it('keeps each link') { expect(links.map { here?(_1) }).to all(be(true)) }
    end
  end

  context 'with a link whose text is not the row path' do
    let(:notes) { ["#{path('ann')} (not made by dude)"] }
    let(:moves) { [['ann  🐶', 'ann']] }

    before do
      link('ann', '/elsewhere')
      link('ann  🐶', 'ann')
    end

    it 'keeps it, names it and moves the other' do
      expect(sut.plan.to_a).to eq([[], moves, notes])
    end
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

  context 'when no link can move' do
    let(:notes) { ['ann', 'ann  🐶'].map { "#{path(_1)} (cannot move)" } }

    before do
      made_links
      stub(Dude::Uninstall::Mover).move { false }
    end

    it 'names each and keeps its dom row' do
      expect(sut.move(sut.plan)).to eq([notes, %w[ann ann]])
    end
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

  context 'with a link to a dude home' do
    let(:rows) { gone }
    let(:notes) { swept(sut(made, rows)) }
    let(:went) { ["#{path('bob')} (points to a gone dude home)"] }
    let(:stays) { ["#{path('bob')} (its dude stays)"] }

    before do
      dont_allow(Dude::Uninstall::Mover).move
      dont_allow(Dir).rmdir
    end

    context 'when its dude went' do
      before { link('bob', '/h/ann') }

      it('names it and keeps it') { expect(notes).to eq(went) }
    end

    context 'when its dude stays' do
      let(:rows) { gone.merge('bob' => { 'home' => '/h/bob' }) }

      before { link('bob', '/h/bob') }

      it('names it and keeps it') { expect(notes).to eq(stays) }

      context 'when a gone row has the same home' do
        let(:gone) { { 'ann' => { 'home' => '/h/bob' } } }

        it('names it as stayed') { expect(notes).to eq(stays) }
      end
    end

    context 'with a home that has moved' do
      let(:gone) { { 'ann' => { 'home' => "#{@root}/ann" } } }

      context 'with a relative link' do
        before { link('bob', '../ann') }

        it('names it and keeps it') { expect(notes).to eq(went) }
      end

      context 'with a link through another link' do
        before do
          link('alias', '..')
          link('bob', "#{path('alias')}/ann")
        end

        it('names it and keeps it') { expect(notes).to eq(went) }
      end
    end

    context 'with a home that the roster has through a link' do
      let(:gone) { { 'ann' => { 'home' => "#{@root}/alias" } } }

      before do
        File.symlink(@root, File.join(@root, 'alias'))
        link('bob', @root)
      end

      it('names it by its real path') { expect(notes).to eq(went) }

      context 'when its dude stays' do
        let(:rows) { { 'bob' => { 'home' => "#{@root}/alias" } } }

        it('names it by its real path') { expect(notes).to eq(stays) }
      end
    end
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

  context 'with a dom folder that it cannot read' do
    before do
      made_links
      File.chmod(0o000, @dom)
    end

    after { File.chmod(0o755, @dom) }

    it 'keeps each dom and names the folder' do
      expect(sut.plan.to_a).to eq([[], [], ["#{@dom} (cannot read)"]])
    end
  end

  it 'does nothing when there is no dom folder' do
    Dir.rmdir(@dom)
    plan = sut.plan
    expect(plan.notes).to eq []
    expect(plan.moves).to eq []
  end
end
