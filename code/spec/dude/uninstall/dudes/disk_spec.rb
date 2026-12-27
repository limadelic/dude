require_relative '../../../spec_helper'
require 'dude/uninstall/dudes'
require 'tmpdir'

describe Dude::Uninstall::Dudes::Disk do
  include RR::DSL

  let(:sut) { described_class.new('/h', '/f', mover, files, dirs) }
  let(:mover) { Object.new }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:links) { [] }
  let(:there) { [] }

  before do
    stub(files).symlink? { links.include?(_1) }
    stub(files).exist? { there.include?(_1) }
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

      it('is false') { expect(sut.absent?('/h/ann')).to be(false) }
    end

    context 'with a broken link' do
      let(:links) { ['/h/ann'] }

      it('is false') { expect(sut.absent?('/h/ann')).to be(false) }
    end
  end

  describe '#move' do
    before { stub(mover).move('/x/ann', '/f/dudes/ann') { :moved } }

    it 'moves the home to the folder by its name' do
      expect(sut.move('ann', '/x/ann')).to eq(:moved)
    end
  end

  describe '#tidy' do
    let(:empty) { true }
    let(:exist) { true }

    before do
      stub(dirs).exist?('/h/dudes') { exist }
      stub(dirs).empty?('/h/dudes') { empty }
    end

    context 'with an empty folder' do
      before { mock(dirs).rmdir('/h/dudes') { :gone } }

      it('removes it') { expect(sut.tidy).to eq(:gone) }
    end

    context 'with something in it' do
      let(:empty) { false }

      it('keeps it') { expect(sut.tidy).to be_nil }
    end

    context 'with no folder' do
      let(:exist) { false }

      it('removes nothing') { expect(sut.tidy).to be_nil }
    end
  end

  context 'with the real default disk' do
    let(:sut) { described_class.new('/h', '/f', mover) }

    it 'has no link' do
      mock(File).symlink?('/h/dudes') { false }
      expect(sut.linked?).to be(false)
    end

    it 'has nothing to tidy' do
      mock(Dir).exist?('/h/dudes') { false }
      dont_allow(Dir).rmdir
      expect(sut.tidy).to be_nil
    end
  end

  context 'with the real disk' do
    let(:sut) { described_class.new(root, File.join(root, 'f')) }
    let(:root) { Dir.mktmpdir }
    let(:dudes) { File.join(root, 'dudes') }
    let(:home) { File.join(dudes, 'ann') }

    before do
      FileUtils.mkdir_p(home)
      File.write(File.join(home, 'CLAUDE.md'), 'mine')
      sut.move('ann', home)
      sut.tidy
    end

    after { FileUtils.remove_entry(root) }

    it 'puts the content in the folder' do
      expect(File.read(File.join(root, 'f/dudes/ann/CLAUDE.md'))).to eq('mine')
    end

    it('leaves no home behind') { expect(sut.absent?(home)).to be(true) }

    it('leaves no empty folder') { expect(sut.absent?(dudes)).to be(true) }
  end

  context 'with the real mover' do
    let(:sut) { described_class.new('/h', '/f') }

    before { stub(Dude::Uninstall::Mover).move('/x', '/f/dudes/a') { :moved } }

    it('moves with it') { expect(sut.move('a', '/x')).to eq(:moved) }
  end
end
