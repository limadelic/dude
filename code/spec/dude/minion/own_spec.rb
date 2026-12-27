require_relative '../../spec_helper'
require_relative '../../../lib/dude/minion'

describe Dude::Minion::Own do
  include RR::DSL

  let(:resolver) { Object.new }
  let(:disk) { Object.new }
  let(:own) { '/dune/CLAUDE.local.md' }
  let(:sut) { described_class.new('dune', resolver, disk) }

  before do
    stub(resolver).path_of('dune') { own }
    stub(disk).realdirpath { |path| path }
  end

  def local?(tool, path) = sut.local?(tool, { 'file_path' => path })

  it('can edit its own') { expect(local?('Edit', own)).to be true }
  it('can write its own') { expect(local?('Write', own)).to be true }
  it('can read its own') { expect(local?('Read', own)).to be true }
  it('has no Bash') { expect(local?('Bash', own)).to be false }
  it('has no MCP') { expect(local?('mcp__x__y', own)).to be false }
  it('has no notebook') { expect(local?('NotebookEdit', own)).to be false }
  it('has no input') { expect(sut.local?('Edit', nil)).to be false }
  it('has no path') { expect(local?('Edit', nil)).to be false }

  it 'cannot edit another' do
    expect(local?('Edit', '/reef/CLAUDE.local.md')).to be false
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

  context 'when its own is behind a link' do
    let(:own) { '/way/x' }

    before { stub(disk).realdirpath(own) { '/dune/x' } }

    it('is its own') { expect(local?('Edit', '/dune/x')).to be true }
  end

  context 'when each path is its own' do
    before { stub(disk).realdirpath { own } }

    it('refuses a relative path') { expect(local?('Edit', 'x')).to be false }
  end

  context 'when only the dots go to its own' do
    let(:dots) { '/dune/in/../CLAUDE.local.md' }

    before { stub(disk).realdirpath(dots) { '/reef/CLAUDE.local.md' } }

    it('is not its own') { expect(local?('Edit', dots)).to be false }
  end

  context 'when only the link goes to its own' do
    let(:dots) { '/reef/out/../CLAUDE.local.md' }

    before { stub(disk).realdirpath(dots) { own } }

    it('is not its own') { expect(local?('Edit', dots)).to be false }
  end

  context 'when it has no local' do
    let(:own) { nil }

    before { stub(disk).realdirpath(nil) { raise TypeError } }

    it('has no own') { expect(local?('Edit', '/dune/x')).to be false }
  end

  context 'when the typed path is a link to another file' do
    before do
      mock(disk).realdirpath(own) { own }.ordered
      mock(disk).realdirpath(own) { '/reef/x' }.ordered
    end

    it('is not its own') { expect(local?('Edit', own)).to be false }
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
