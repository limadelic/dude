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

  it('has no input') { expect(sut.local?('Edit', nil)).to be false }
  it('has no path') { expect(local?('Edit', nil)).to be false }

  context 'when its own is on the disk' do
    before { stub(disk).realdirpath(own) { own } }

    it('can edit its own') { expect(local?('Edit', own)).to be true }
    it('can write its own') { expect(local?('Write', own)).to be true }
    it('can read its own') { expect(local?('Read', own)).to be true }
    it('has no Bash') { expect(local?('Bash', own)).to be false }
    it('has no MCP') { expect(local?('mcp__x__y', own)).to be false }
    it('has no notebook') { expect(local?('NotebookEdit', own)).to be false }

    context 'when the path is another local' do
      let(:reef) { '/reef/CLAUDE.local.md' }

      before { stub(disk).realdirpath(reef) { reef } }

      it('cannot edit another') { expect(local?('Edit', reef)).to be false }
    end

    context 'when the path has dots' do
      let(:dots) { '/reef/../dune/CLAUDE.local.md' }

      before { mock(disk).realdirpath(dots) { own } }

      it('is its own') { expect(local?('Edit', dots)).to be true }
    end

    context 'when it is a link to its own' do
      before { mock(disk).realdirpath('/in/x').twice { own } }

      it('is its own') { expect(local?('Edit', '/in/x')).to be true }
    end

    context 'when the path is relative' do
      let(:rel) { 'CLAUDE.local.md' }
      let(:any_local) { satisfy { _1.end_with?('CLAUDE.local.md') } }

      before { stub(disk).realdirpath(any_local) { own } }

      it('refuses a relative path') { expect(local?('Edit', rel)).to be false }
    end

    context 'when only the expanded path is its own' do
      let(:dots) { '/dune/in/../CLAUDE.local.md' }

      before { stub(disk).realdirpath(dots) { '/reef/CLAUDE.local.md' } }

      it('is not its own') { expect(local?('Edit', dots)).to be false }
    end

    context 'when only the link goes to its own' do
      let(:dots) { '/reef/out/../CLAUDE.local.md' }
      let(:expanded) { '/reef/CLAUDE.local.md' }

      before do
        stub(disk).realdirpath(dots) { own }
        stub(disk).realdirpath(expanded) { expanded }
      end

      it('is not its own') { expect(local?('Edit', dots)).to be false }
    end

    context 'when the typed path resolves to a file with another name' do
      before { stub(disk).realdirpath('/dune/x') { '/reef/x' } }

      it('is not its own') { expect(local?('Edit', '/dune/x')).to be false }
    end
  end

  context 'when its own is behind a link' do
    let(:own) { '/way/x' }

    before do
      stub(disk).realdirpath(own) { '/dune/x' }
      stub(disk).realdirpath('/dune/x') { '/dune/x' }
    end

    it('is its own') { expect(local?('Edit', '/dune/x')).to be true }
  end

  context 'when it has no local' do
    let(:own) { nil }

    before { stub(disk).realdirpath(nil) { raise TypeError } }

    it('has no own') { expect(local?('Edit', '/dune/x')).to be false }
  end

  context 'with the default disk and resolver' do
    let(:sut) { described_class.new('dune') }

    before do
      mock(Dude::Local::Resolver).path_of('dune') { own }
      mock(File).realdirpath(own) { own }.times(3)
    end

    it('is its own on the disk') { expect(local?('Edit', own)).to be true }
  end
end
