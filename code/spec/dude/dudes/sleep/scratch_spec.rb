require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/scratch'
require 'fileutils'
require 'tmpdir'

describe Dude::Dudes::Sleep::Scratch do
  around do |example|
    Dir.mktmpdir('scratch') do |home|
      @home = home
      example.run
    end
  end

  let(:home) { @home }
  let(:sut) { described_class.new('1a2b3c4d', home: home) }
  let(:tmp) { File.join(home, '.claude', 'jobs', '1a2b3c4d', 'tmp') }
  let(:off) { File.join(home, '.claude', 'dude', 'off') }
  let(:parked) { File.join(off, '1a2b3c4d') }
  let(:target) { File.join(home, '.claude', 'jobs', '5e6f7a8b', 'tmp') }

  before { FileUtils.mkdir_p(File.join(home, '.claude', 'jobs', '5e6f7a8b')) }

  def make(dir, *names)
    FileUtils.mkdir_p(dir)
    names.each { |name| File.write(File.join(dir, name), name) }
  end

  def read(dir, name)
    File.read(File.join(dir, name))
  end

  describe '#park' do
    context 'when the tmp folder has files' do
      before { make(tmp, 'notes.txt', 'draft.md') }

      it 'renames the folder into the off folder, keyed by the job' do
        sut.park
        expect(Dir.children(parked).sort).to eq(%w[draft.md notes.txt])
        expect(File.exist?(tmp)).to be(false)
      end
    end

    context 'when the tmp folder is empty' do
      before { FileUtils.mkdir_p(tmp) }

      it 'makes nothing in the off folder' do
        sut.park
        expect(File.exist?(off)).to be(false)
        expect(File.directory?(tmp)).to be(true)
      end
    end

    context 'when there is no tmp folder' do
      it 'makes nothing in the off folder' do
        sut.park
        expect(File.exist?(off)).to be(false)
      end
    end
  end

  describe '#restore' do
    context 'when the new job has no tmp folder' do
      before { make(parked, 'notes.txt') }

      it 'renames the whole folder to the tmp of the new job' do
        sut.restore('5e6f7a8b')
        expect(Dir.children(target)).to eq(['notes.txt'])
        expect(File.exist?(parked)).to be(false)
      end
    end

    context 'when the new job already has a tmp folder' do
      before do
        make(parked, 'notes.txt', 'draft.md')
        make(target, 'draft.md', 'fresh.txt')
      end

      it 'moves each entry in, keeping the new one where the names clash' do
        sut.restore('5e6f7a8b')
        names = %w[draft.md fresh.txt notes.txt]
        expect(Dir.children(target).sort).to eq(names)
        expect(read(parked, 'draft.md')).to eq('draft.md')
        expect(Dir.children(parked)).to eq(['draft.md'])
      end

      it 'keeps the off folder while an entry is still in it' do
        sut.restore('5e6f7a8b')
        expect(File.directory?(parked)).to be(true)
      end
    end

    context 'when an entry is a locked folder' do
      let(:vault) { File.join(target, 'vault') }

      before do
        FileUtils.mkdir_p(target)
        FileUtils.mkdir_p(File.join(parked, 'vault'))
        File.chmod(0o000, File.join(parked, 'vault'))
      end

      after do
        [vault, File.join(parked, 'vault')].each do |dir|
          File.chmod(0o755, dir) if File.exist?(dir)
        end
      end

      it 'moves the folder in and gives it back its mode' do
        sut.restore('5e6f7a8b')
        expect(File.stat(vault).mode & 0o777).to eq(0)
      end
    end

    context 'when an entry is a link to nothing' do
      before do
        FileUtils.mkdir_p([target, parked])
        File.symlink('/no/such/place', File.join(parked, 'latest'))
      end

      it 'moves the link in' do
        sut.restore('5e6f7a8b')
        expect(File.readlink(File.join(target, 'latest'))).to eq(
          '/no/such/place'
        )
      end
    end

    context 'when the new job has a tmp folder and nothing clashes' do
      before do
        make(parked, 'notes.txt')
        make(target, 'fresh.txt')
      end

      it 'moves all entries in and removes the empty off folder' do
        sut.restore('5e6f7a8b')
        expect(Dir.children(target).sort).to eq(%w[fresh.txt notes.txt])
        expect(File.exist?(parked)).to be(false)
      end
    end

    context 'when there is no off folder' do
      it 'does nothing' do
        sut.restore('5e6f7a8b')
        expect(File.exist?(target)).to be(false)
      end
    end

    context 'when the off folder cannot be moved back' do
      before do
        make(parked, 'notes.txt')
        allow(File).to receive(:rename).and_raise(Errno::EACCES)
      end

      it 'lets the error go by and keeps the off folder and its files' do
        expect { sut.restore('5e6f7a8b') }.not_to raise_error
        expect(Dir.children(parked)).to eq(['notes.txt'])
      end
    end

    context 'when the off folder is read-only' do
      before do
        make(parked, 'notes.txt')
        make(target, 'fresh.txt')
        File.chmod(0o555, parked)
      end

      after { File.chmod(0o755, parked) }

      it 'moves nothing and keeps the off folder whole' do
        expect { sut.restore('5e6f7a8b') }.not_to raise_error
        expect(Dir.children(parked)).to eq(['notes.txt'])
        expect(Dir.children(target)).to eq(['fresh.txt'])
      end
    end
  end
end
