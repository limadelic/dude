require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion::Own do
  include RR::DSL

  let(:resolver) { Object.new }
  let(:disk) { Object.new }
  let(:own) { '/dune/CLAUDE.local.md' }
  let(:sut) { described_class.new('dune', resolver, disk) }

  before { stub(resolver).path_of('dune') { own } }

  def local?(tool, path) = sut.local?(tool, { 'file_path' => path })
  def edit?(path) = local?('Edit', path)

  it('has no input') { expect(sut.local?('Edit', nil)).to be false }
  it('has no path') { expect(edit?(nil)).to be false }

  context 'when its own is on the disk' do
    before { stub(disk).realdirpath(own) { own } }

    it('can edit its own') { expect(edit?(own)).to be true }
    it('can write its own') { expect(local?('Write', own)).to be true }
    it('can read its own') { expect(local?('Read', own)).to be true }
    it('has no Bash') { expect(local?('Bash', own)).to be false }
    it('has no MCP') { expect(local?('mcp__x__y', own)).to be false }
    it('has no notebook') { expect(local?('NotebookEdit', own)).to be false }

    context 'when the path is another local' do
      let(:reef) { '/reef/CLAUDE.local.md' }

      before { stub(disk).realdirpath(reef) { reef } }

      it('cannot edit another') { expect(edit?(reef)).to be false }
    end

    context 'when the path has dots' do
      let(:dots) { '/reef/../dune/CLAUDE.local.md' }

      before { mock(disk).realdirpath(dots) { own } }

      it('is its own with dots') { expect(edit?(dots)).to be true }
    end

    context 'when it is a link to its own' do
      before { mock(disk).realdirpath('/in/x').twice { own } }

      it('is its own through a link') { expect(edit?('/in/x')).to be true }
    end

    context 'when the path is relative' do
      let(:own) { File.expand_path('local.md') }

      before { stub(disk).realdirpath('local.md') { own } }

      it('refuses a relative path') { expect(edit?('local.md')).to be false }
    end

    context 'when only the expanded path is its own' do
      let(:dots) { '/dune/in/../CLAUDE.local.md' }

      before { stub(disk).realdirpath(dots) { '/reef/CLAUDE.local.md' } }

      it('refuses a real path that differs') { expect(edit?(dots)).to be false }
    end

    context 'when only the link goes to its own' do
      let(:dots) { '/reef/out/../CLAUDE.local.md' }
      let(:expanded) { '/reef/CLAUDE.local.md' }

      before do
        stub(disk).realdirpath(dots) { own }
        stub(disk).realdirpath(expanded) { expanded }
      end

      it('refuses a dotted link') { expect(edit?(dots)).to be false }
    end

    context 'when the typed path resolves to a file with another name' do
      before { stub(disk).realdirpath('/dune/x') { '/reef/x' } }

      it('refuses another file name') { expect(edit?('/dune/x')).to be false }
    end
  end

  context 'when its own is behind a link' do
    let(:own) { '/way/x' }

    before do
      stub(disk).realdirpath(own) { '/dune/x' }
      stub(disk).realdirpath('/dune/x') { '/dune/x' }
    end

    it('is its own through its link') { expect(edit?('/dune/x')).to be true }
  end

  context 'when it has no local' do
    let(:own) { nil }

    before { stub(disk).realdirpath(nil) { raise TypeError } }

    it('has no own') { expect(edit?('/dune/x')).to be false }
  end
end

describe Dude::Minion::Own, 'with the default disk and resolver' do
  include RR::DSL

  let(:own) { '/dune/CLAUDE.local.md' }
  let(:sut) { described_class.new('dune') }

  before do
    mock(Dude::Local::Resolver).path_of('dune') { own }
    mock(Dude::Files).realdirpath(own) { own }.times(3)
  end

  def edit?(path) = sut.local?('Edit', { 'file_path' => path })

  it('is its own on the real disk') { expect(edit?(own)).to be true }
end
