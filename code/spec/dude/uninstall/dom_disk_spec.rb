require_relative '../../spec_helper'
require 'dude/uninstall/dom_disk'

module Dude
  class Uninstall
    describe DomDisk do
      let(:sut) { described_class.new }

      describe '#dir?' do
        before { mock(files).directory?('/p') { true } }

        it('asks Files if it is a folder') { expect(sut.dir?('/p')).to be true }
      end

      describe '#readable?' do
        before do
          mock(files).readable?('/p') { true }
          mock(files).executable?('/p') { true }
        end

        it('is readable') { expect(sut.readable?('/p')).to be true }
      end

      describe '#exist?' do
        before { mock(files).exist?('/p') { true } }

        it('asks Files if the path exists') do
          expect(sut.exist?('/p')).to be true
        end
      end

      describe '#link?' do
        before { mock(files).symlink?('/p') { true } }

        it('asks Files if it is a link') { expect(sut.link?('/p')).to be true }
      end

      describe '#readlink' do
        before { mock(files).readlink('/p') { '/t' } }

        it('reads the target of the link') do
          expect(sut.readlink('/p')).to eq '/t'
        end
      end

      describe '#children' do
        before { mock(files).children('/p') { ['a'] } }

        it('lists the names') { expect(sut.children('/p')).to eq ['a'] }
      end

      describe '#empty?' do
        before { mock(files).empty?('/p') { true } }

        it('is empty') { expect(sut.empty?('/p')).to be true }
      end

      describe '#rmdir' do
        before { mock(files).rmdir('/p') }

        it('removes the folder') { sut.rmdir('/p') }
      end

      describe '#real' do
        before { mock(RealPath).of('/p') { '/r' } }

        it('gives the real path') { expect(sut.real('/p')).to eq '/r' }
      end

      describe '#move' do
        before { mock(Mover).move('/a', '/b') { true } }

        it('moves the file') { expect(sut.move('/a', '/b')).to be true }
      end
    end
  end
end
