require_relative '../../spec_helper'
require 'dude/uninstall/dom_disk'

describe Dude::Uninstall::DomDisk do
  include RR::DSL

  let(:sut) { described_class.new }

  describe '#dir?' do
    before { mock(Dir).exist?('/p') { true } }

    it('asks Dir if the path is a folder') { expect(sut.dir?('/p')).to be true }
  end

  describe '#readable?' do
    before do
      mock(File).readable?('/p') { true }
      mock(File).executable?('/p') { true }
    end

    it('is readable') { expect(sut.readable?('/p')).to be true }
  end

  describe '#exist?' do
    before { mock(File).exist?('/p') { true } }

    it('asks File if the path exists') { expect(sut.exist?('/p')).to be true }
  end

  describe '#link?' do
    before { mock(File).symlink?('/p') { true } }

    it('asks File if the path is a link') { expect(sut.link?('/p')).to be true }
  end

  describe '#readlink' do
    before { mock(File).readlink('/p') { '/t' } }

    it('reads the target of the link') { expect(sut.readlink('/p')).to eq '/t' }
  end

  describe '#children' do
    before { mock(Dir).children('/p') { ['a'] } }

    it('lists the names') { expect(sut.children('/p')).to eq ['a'] }
  end

  describe '#empty?' do
    before { mock(Dir).empty?('/p') { true } }

    it('is empty') { expect(sut.empty?('/p')).to be true }
  end

  describe '#rmdir' do
    before { mock(Dir).rmdir('/p') }

    it('removes the folder') { sut.rmdir('/p') }
  end

  describe '#real' do
    before { mock(Dude::Uninstall::RealPath).of('/p') { '/r' } }

    it('gives the real path') { expect(sut.real('/p')).to eq '/r' }
  end

  describe '#move' do
    before { mock(Dude::Uninstall::Mover).move('/a', '/b') { true } }

    it('moves the file') { expect(sut.move('/a', '/b')).to be true }
  end
end
