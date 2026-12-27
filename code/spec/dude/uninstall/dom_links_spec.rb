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

  context 'with both links of a dom and no staying dude' do
    before { made_links }

    let(:plan) { sut.plan }

    it('leaves the dom name') { expect(plan.leaving).to eq ['ann'] }
    let(:moves) { [['ann', 'ann'], ['ann  🐶', 'ann']] }

    it('moves both links') { expect(plan.moves).to eq moves }
    it('names nothing') { expect(plan.notes).to eq [] }
  end

  context 'when both links move' do
    before do
      made_links
      result
    end

    let(:result) { sut.move(sut.plan) }

    it('returns no failures') { expect(result).to eq [[], []] }
    it('moves the first link') { expect(moved?('ann')).to be true }
    it('moves the second link') { expect(moved?('ann  🐶')).to be true }
    it('removes the empty dom folder') { expect(Dir.exist?(@dom)).to be false }
  end

  context 'when a user file is in the dom' do
    before do
      made_links
      File.write(path('notes.txt'), 'mine')
      sut.move(sut.plan)
    end

    it('keeps the dom folder') { expect(Dir.exist?(@dom)).to be true }
  end

  context 'when the dom is not in the roster' do
    before { made_links }

    let(:plan) { sut({}, gone, ['ann']).plan }

    it('plans no move') { expect(plan.moves).to eq [] }
    it('keeps the link') { expect(here?('ann')).to be true }
  end

  context 'when both links are missing' do
    let(:plan) { sut.plan }

    it('leaves the dom name') { expect(plan.leaving).to eq ['ann'] }
    it('plans no move') { expect(plan.moves).to eq [] }
  end

  context 'when the dom has a path and no label' do
    before { link('ann', '/code') }

    let(:plan) { sut({ 'ann' => { 'path' => '/code' } }).plan }

    it('leaves the row') { expect(plan.leaving).to eq ['ann'] }
    it('moves the path link') { expect(plan.moves).to eq [['ann', 'ann']] }
    it('names nothing') { expect(plan.notes).to eq [] }
  end

  context 'when the dom has a label and no path' do
    before { link('ann  🐶', 'ann') }

    let(:plan) { sut({ 'ann' => { 'label' => '~/dom/ann  🐶' } }).plan }

    it('leaves the row') { expect(plan.leaving).to eq ['ann'] }
    let(:moves) { [['ann  🐶', 'ann']] }

    it('moves the label link') { expect(plan.moves).to eq moves }
    it('names nothing') { expect(plan.notes).to eq [] }
  end

  context 'when the dom has neither label nor path' do
    before { link('ann', '/code') }

    let(:plan) { sut({ 'ann' => {} }).plan }

    it('leaves the row') { expect(plan.leaving).to eq ['ann'] }
    it('moves nothing') { expect(plan.moves).to eq [] }
    it('names nothing') { expect(plan.notes).to eq [] }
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

    let(:plan) { sut.plan }

    it('keeps it and names it') { expect(plan.to_a).to eq([[], moves, notes]) }
  end

  context 'with a link whose text is not the dom name' do
    before do
      link('ann', '/code')
      link('ann  🐶', 'other')
    end

    let(:plan) { sut.plan }

    let(:notes) { ["#{path('ann  🐶')} (not made by dude)"] }

    it('names the link') { expect(plan.notes).to eq notes }
    it('leaves the row') { expect(plan.leaving).to eq [] }
  end

  context 'with a dom link that is a folder' do
    before { Dir.mkdir(path('ann')) }

    let(:notes) { ["#{path('ann')} (not made by dude)"] }

    it('names the folder') { expect(sut.plan.notes).to eq notes }
  end

  context 'when no link can move' do
    let(:notes) { ['ann', 'ann  🐶'].map { "#{path(_1)} (cannot move)" } }

    before do
      made_links
      stub(Dude::Uninstall::Mover).move { false }
    end

    let(:result) { sut.move(sut.plan) }

    it('names each link') { expect(result.first).to eq notes }
    it('keeps the dom row') { expect(result.last).to eq %w[ann ann] }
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

    let(:plan) { sut(doms).plan }

    let(:leaving) { ['ann', fork] }

    it('leaves the parent and the fork') { expect(plan.leaving).to eq leaving }
    it('moves the fork link') { expect(plan.moves.last).to eq [fork, fork] }
    it('names nothing') { expect(plan.notes).to eq [] }

    context 'when a dude of the fork stays' do
      let(:rows) { gone.merge('bob' => { 'home' => '/h/bob', 'dom' => fork }) }
      let(:plan) { sut(doms, rows).plan }

      it('leaves nothing') { expect(plan.leaving).to eq [] }
      it('moves nothing') { expect(plan.moves).to eq [] }
    end

    context 'when the fork moves' do
      let(:dom) { sut(doms) }

      before { dom.move(dom.plan) }

      it('moves the fork link') { expect(moved?(fork)).to be true }
      let(:target) { File.join(@folder, 'dom', fork) }

      it('points to the parent') { expect(File.readlink(target)).to eq 'ann' }
      it('removes the dom folder') { expect(Dir.exist?(@dom)).to be false }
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

  context 'with a link to anything else' do
    before { link('mine', '/elsewhere') }

    it('names nothing') { expect(sut.plan.notes).to eq [] }
    it('keeps the link') { expect(here?('mine')).to be true }
  end

  context 'with a link whose home is missing' do
    before { link('ghost', '/nowhere') }

    let(:rows) { { 'ann' => { 'home' => '/nowhere-else' } } }

    it('names nothing') { expect(sut(made, rows).plan.notes).to eq [] }
  end

  context 'with a dom folder that it cannot read' do
    before do
      made_links
      File.chmod(0o000, @dom)
    end

    after { File.chmod(0o755, @dom) }

    let(:plan) { sut.plan.to_a }
    let(:notes) { [[], [], ["#{@dom} (cannot read)"]] }

    it('keeps each dom and names the folder') { expect(plan).to eq notes }
  end

  context 'when there is no dom folder' do
    before { Dir.rmdir(@dom) }

    let(:plan) { sut.plan }

    it('names nothing') { expect(plan.notes).to eq [] }
    it('moves nothing') { expect(plan.moves).to eq [] }
  end
end
