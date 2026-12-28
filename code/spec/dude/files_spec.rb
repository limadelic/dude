require_relative '../spec_helper'
require_relative '../../lib/dude/files'

module Dude
  describe Files do
    let(:sut) { described_class }
    let(:path) { '/fixture/.claude/dude/off.json' }
    let(:temp) { "#{path}.tmp.#{$$}" }
    let(:data) { { 'a' => 1 } }
    let(:error) { JSON::ParserError }

    describe '.json' do
      context 'when there is no file' do
        before do
          stub(File).read(path, encoding: 'UTF-8') { raise Errno::ENOENT }
        end

        it('reads a missing file as nil') { expect(sut.json(path)).to be_nil }
      end

      context 'when the file has JSON' do
        before do
          stub(File).read(path, encoding: 'UTF-8') { JSON.generate(data) }
        end

        it('reads the parsed file') { expect(sut.json(path)).to eq(data) }
      end

      context 'when the file has null' do
        before { stub(File).read(path, encoding: 'UTF-8') { 'null' } }

        it('reads null as nil') { expect(sut.json(path)).to be_nil }
      end

      context 'when the file is broken' do
        before { stub(File).read(path, encoding: 'UTF-8') { '{' } }

        it('raises') { expect { sut.json(path) }.to raise_error(error) }
      end
    end

    describe '.found' do
      context 'when the file has text' do
        before { stub(File).read(path) { 'text' } }

        it('reads the text of the file') do
          expect(sut.found(path)).to eq('text')
        end
      end

      context 'when there is no file' do
        before do
          stub(File).read(path) { raise Errno::ENOENT }
        end

        it('reads nothing') { expect(sut.found(path)).to be_nil }
      end

      context 'when the file cannot be read' do
        before do
          stub(File).read(path) { raise Errno::EACCES }
        end

        it('raises') do
          expect { sut.found(path) }.to raise_error(Errno::EACCES)
        end
      end
    end

    describe '.text' do
      context 'when the file has text' do
        before { stub(File).read(path) { 'text' } }

        it('reads the text of the file') do
          expect(sut.text(path)).to eq('text')
        end
      end

      context 'when there is no file' do
        before do
          stub(File).read(path) { raise Errno::ENOENT }
        end

        it('reads nothing') { expect(sut.text(path)).to be_nil }
      end

      context 'when the file cannot be read' do
        before do
          stub(File).read(path) { raise Errno::EACCES }
        end

        it('reads nothing') { expect(sut.text(path)).to be_nil }
      end
    end

    describe '.replace' do
      before do
        mock(File).write(temp, 'text').ordered
        mock(File).rename(temp, path).ordered
      end

      it('writes beside the file, then renames') { sut.replace(path, 'text') }
    end

    describe '.save' do
      before do
        stub(FileUtils).mkdir_p
        stub(File).write
        stub(File).rename
      end

      context 'the order' do
        before do
          mock(FileUtils).mkdir_p('/fixture/.claude/dude').ordered
          mock(File).write(temp, '{"a":1}').ordered
          mock(File).rename(temp, path).ordered
        end

        it('makes the folder, writes, then renames') { sut.save(path, data) }
      end
    end

    describe '.broken' do
      it('gives the JSON parse error') { expect(sut.broken).to eq(error) }
    end

    describe '.refused' do
      it('gives the access error') { expect(sut.refused).to eq(Errno::EACCES) }
    end

    describe '.gone' do
      it('gives the missing file error') do
        expect(sut.gone).to eq(Errno::ENOENT)
      end
    end

    describe '.directory?' do
      before { mock(Dir).exist?('/fixture') { true } }

      it('asks Dir.exist?') { expect(sut.directory?('/fixture')).to be true }
    end

    describe '.mktmpdir' do
      before { mock(Dir).mktmpdir('claude') { 'folder' } }

      it('gives the temp folder') do
        expect(sut.mktmpdir('claude')).to eq('folder')
      end
    end

    describe '.tempfile' do
      before { mock(Tempfile).create('claude') { 'made' } }

      it('gives the temp file') { expect(sut.tempfile('claude')).to eq('made') }
    end

    describe '.read' do
      before { mock(File).read('/fixture/a') { 'a' } }

      it('gives the call to File') { expect(sut.read('/fixture/a')).to eq('a') }
    end

    describe '.glob' do
      before { mock(Dir).glob('*') { [] } }

      it('gives the call to Dir') { expect(sut.glob('*')).to eq([]) }
    end

    describe '.mv' do
      before { mock(FileUtils).mv('/a', '/b') }

      it('gives the call to FileUtils') { sut.mv('/a', '/b') }
    end

    describe '.cp' do
      before { mock(FileUtils).cp('/a', '/b') { :copied } }

      it('gives the copy') { expect(sut.cp('/a', '/b')).to eq(:copied) }
    end

    describe '.mtime' do
      before { mock(File).mtime('/a') { :time } }

      it('gives the time') { expect(sut.mtime('/a')).to eq(:time) }
    end

    describe '.file?' do
      before { mock(File).file?('/a') { true } }

      it('asks File for a file') { expect(sut.file?('/a')).to be true }
    end

    describe '.data' do
      it('gives nil for no text') { expect(sut.data(nil)).to be_nil }

      it('gives nil for broken JSON') { expect(sut.data('{')).to be_nil }

      it('gives nil for JSON null') { expect(sut.data('null')).to be_nil }

      it('gives the parsed JSON') { expect(sut.data('{"a":1}')).to eq(data) }
    end

    describe '.digest' do
      let(:hex) { Digest::SHA1.hexdigest('plum') }

      it('gives the hex digest') { expect(sut.digest('plum')).to eq(hex) }
    end

    describe '.entries' do
      context 'when there is no folder' do
        before { stub(Dir).children('/fixture') { raise Errno::ENOENT } }

        it('gives no names') { expect(sut.entries('/fixture')).to eq([]) }
      end

      context 'when the folder is there' do
        before { stub(Dir).children('/fixture') { ['a'] } }

        it('gives the names') { expect(sut.entries('/fixture')).to eq(['a']) }
      end
    end

    describe '.seen' do
      context 'when there is no file' do
        before { stub(File).stat('/fixture/a') { raise Errno::ENOENT } }

        it('gives nil') { expect(sut.seen('/fixture/a')).to be_nil }
      end

      context 'when the file is there' do
        before { stub(File).stat('/fixture/a') { :stat } }

        it('gives the stat') { expect(sut.seen('/fixture/a')).to eq(:stat) }
      end
    end

    describe '.all' do
      before { mock(Dir).glob('*', File::FNM_DOTMATCH) { ['.a'] } }

      it('gives the hidden files too') { expect(sut.all('*')).to eq(['.a']) }
    end

    describe '.open_lock' do
      let(:lock) { '/a.lock' }
      let(:flags) { File::RDWR | File::CREAT }

      context 'without a block' do
        before { mock(File).open(lock, flags) { :file } }

        it('opens for update') { expect(sut.open_lock(lock)).to eq(:file) }
      end

      context 'with a block' do
        before { stub(File).open(lock, flags) { |*, &block| block.call(:io) } }

        it('yields the file') do
          expect(sut.open_lock(lock, &:itself)).to eq(:io)
        end
      end

      context 'when the file cannot be opened' do
        before { stub(File).open(lock, flags) { raise Errno::ENOENT } }

        it('raises') do
          expect { sut.open_lock(lock) }.to raise_error(Errno::ENOENT)
        end
      end
    end

    describe '.lock' do
      let(:file) { Object.new }

      context 'when the lock is free' do
        before { mock(file).flock(File::LOCK_EX) { 0 } }

        it('takes the lock') { sut.lock(file) }
      end

      context 'when flock fails' do
        before { stub(file).flock(File::LOCK_EX) { raise Errno::ENOLCK } }

        it('raises') { expect { sut.lock(file) }.to raise_error(Errno::ENOLCK) }
      end
    end

    describe '.try_lock' do
      let(:file) { Object.new }
      let(:flags) { File::LOCK_EX | File::LOCK_NB }

      context 'when the lock is free' do
        before { stub(file).flock(flags) { 0 } }

        it('takes the lock') { expect(sut.try_lock(file)).to eq(0) }
      end

      context 'when the lock is held' do
        before { stub(file).flock(flags) { false } }

        it('gives false') { expect(sut.try_lock(file)).to be false }
      end
    end

    describe '.lock_within' do
      let(:file) { Object.new }

      context 'when the lock is free' do
        before do
          mock(Clock).timeout(2) { |&block| block.call }
          stub(file).flock(File::LOCK_EX) { 0 }
        end

        it('takes the lock in time') do
          expect(sut.lock_within(file, 2)).to eq(0)
        end
      end

      context 'when the time runs out' do
        before { stub(Clock).timeout(2) { raise Timeout::Error } }

        it('gives nil') { expect(sut.lock_within(file, 2)).to be_nil }
      end

      context 'when flock fails' do
        before do
          stub(Clock).timeout(2) { |&block| block.call }
          stub(file).flock(File::LOCK_EX) { raise Errno::ENOLCK }
        end

        it('gives nil') { expect(sut.lock_within(file, 2)).to be_nil }
      end

      context 'when flock is not supported' do
        before do
          stub(Clock).timeout(2) { |&block| block.call }
          stub(file).flock(File::LOCK_EX) { raise Errno::EOPNOTSUPP }
        end

        it('gives nil') { expect(sut.lock_within(file, 2)).to be_nil }
      end
    end
  end
end
