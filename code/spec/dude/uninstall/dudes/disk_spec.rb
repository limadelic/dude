require_relative '../../../spec_helper'
require 'dude/uninstall/dudes'

describe Dude::Uninstall::Dudes::Disk do
  include RR::DSL

  let(:sut) { described_class.new('/h', '/f', mover, files) }
  let(:mover) { Object.new }
  let(:files) { Object.new }
  let(:links) { [] }
  let(:there) { [] }

  before do
    stub(files).symlink?('/h/dudes') { links.include?('/h/dudes') }
    stub(files).symlink?('/h/ann') { links.include?('/h/ann') }
    stub(files).exist?('/h/ann') { there.include?('/h/ann') }
  end

  describe '#linked?' do
    it('is false for a folder') { expect(sut.linked?).to be(false) }

    context 'with a link' do
      let(:links) { ['/h/dudes'] }

      it('is true') { expect(sut.linked?).to be(true) }
    end
  end

  describe '#absent?' do
    it('is true for no file') { expect(sut.absent?('/h/ann')).to be(true) }

    it('is false for no path') { expect(sut.absent?('')).to be(false) }

    context 'with a home' do
      let(:there) { ['/h/ann'] }

      it('is false for a home') { expect(sut.absent?('/h/ann')).to be(false) }
    end

    context 'with a broken link' do
      let(:links) { ['/h/ann'] }

      it('is false for a link') { expect(sut.absent?('/h/ann')).to be(false) }
    end
  end

  describe '#move' do
    before { mock(mover).move('/x/ann', '/f/dudes/ann') { :moved } }

    it('moves the home') { expect(sut.move('ann', '/x/ann')).to eq(:moved) }
  end

  describe '#tidy' do
    let(:empty) { true }
    let(:exist) { true }

    before do
      stub(files).directory?('/h/dudes') { exist }
      stub(files).empty?('/h/dudes') { empty }
    end

    context 'with an empty folder' do
      before { mock(files).rmdir('/h/dudes') { :gone } }

      it('removes it') { expect(sut.tidy).to eq(:gone) }
    end

    context 'with something in it' do
      let(:empty) { false }

      it('keeps it') { expect(sut.tidy).to be_nil }
    end

    context 'with no folder' do
      let(:exist) { false }
      let(:empty) { raise Errno::ENOENT }

      it('removes nothing with no folder') { expect(sut.tidy).to be_nil }
    end
  end

  context 'with the default files' do
    let(:sut) { described_class.new('/h', '/f', mover) }

    before { mock(Dude::Files).symlink?('/h/dudes') { true } }

    it('takes the link from File') { expect(sut.linked?).to be(true) }
  end

  context 'with the default files and a folder' do
    let(:sut) { described_class.new('/h', '/f', mover) }

    before do
      mock(Dude::Files).directory?('/h/dudes') { true }
      mock(Dude::Files).empty?('/h/dudes') { true }
      mock(Dude::Files).rmdir('/h/dudes') { :gone }
    end

    it('removes the folder with Files') { expect(sut.tidy).to eq(:gone) }
  end

  context 'with the default files and no folder' do
    let(:sut) { described_class.new('/h', '/f', mover) }

    before do
      mock(Dude::Files).directory?('/h/dudes') { false }
      stub(Dude::Files).empty?('/h/dudes') { raise Errno::ENOENT }
      dont_allow(Dude::Files).rmdir
    end

    it('removes nothing with Files and no folder') do
      expect(sut.tidy).to be_nil
    end
  end

  context 'with the default mover' do
    let(:sut) { described_class.new('/h', '/f') }

    before { mock(Dude::Uninstall::Mover).move('/x', '/f/dudes/a') { :moved } }

    it('moves with Mover') { expect(sut.move('a', '/x')).to eq(:moved) }
  end
end
