require_relative '../spec_helper'
require_relative '../../lib/dude/files'

module Dude
  describe Files do
    let(:path) { '/fixture/.claude/dude/off.json' }
    let(:temp) { "#{path}.tmp.#{$$}" }
    let(:data) { { 'a' => 1 } }

    describe '.json' do
      subject(:json) { described_class.json(path) }

      context 'when there is no file' do
        before do
          stub(File).read(path, encoding: 'UTF-8') { raise Errno::ENOENT }
        end

        it('reads a missing file as nil') { expect(json).to be_nil }
      end

      context 'when the file has JSON' do
        before do
          stub(File).read(path, encoding: 'UTF-8') { JSON.generate(data) }
        end

        it('reads the parsed file') { expect(json).to eq(data) }
      end

      context 'when the file has null' do
        before { stub(File).read(path, encoding: 'UTF-8') { 'null' } }

        it('reads null as nil') { expect(described_class.json(path)).to be_nil }
      end

      context 'when the file is broken' do
        before { stub(File).read(path, encoding: 'UTF-8') { '{' } }

        it('raises') { expect { json }.to raise_error(JSON::ParserError) }
      end
    end

    describe '.found' do
      context 'when the file has text' do
        before { stub(File).read(path) { 'text' } }

        it('reads the text of the file') do
          expect(described_class.found(path)).to eq('text')
        end
      end

      context 'when there is no file' do
        before do
          stub(File).read(path) { raise Errno::ENOENT }
        end

        it('reads nothing') { expect(described_class.found(path)).to be_nil }
      end

      context 'when the file cannot be read' do
        before do
          stub(File).read(path) { raise Errno::EACCES }
        end

        it('raises') do
          expect { described_class.found(path) }.to raise_error(Errno::EACCES)
        end
      end
    end

    describe '.head' do
      let(:opened) { 'first' }
      subject(:head) do
        stub(File).open(path) { opened }
        described_class.head(path)
      end

      it('is the first line') { expect(head).to eq 'first' }

      context 'when there is no file' do
        let(:opened) { raise Errno::ENOENT }

        it('is nil') { expect(head).to be_nil }
      end

      context 'when the file is a folder' do
        let(:opened) { raise Errno::EISDIR }

        it('is nil') { expect(head).to be_nil }
      end

      context 'when the file cannot be read' do
        let(:opened) { raise Errno::EACCES }

        it('is nil') { expect(head).to be_nil }
      end
    end

    describe '.text' do
      context 'when the file has text' do
        before { stub(File).read(path) { 'text' } }

        it('reads the text of the file') do
          expect(described_class.text(path)).to eq('text')
        end
      end

      context 'when there is no file' do
        before do
          stub(File).read(path) { raise Errno::ENOENT }
        end

        it('reads nothing') { expect(described_class.text(path)).to be_nil }
      end

      context 'when the file cannot be read' do
        before do
          stub(File).read(path) { raise Errno::EACCES }
        end

        it('reads nothing') { expect(described_class.text(path)).to be_nil }
      end
    end

    describe '.replace' do
      before do
        mock(File).write(temp, 'text').ordered
        mock(File).rename(temp, path).ordered
      end

      it('writes beside the file, then renames') do
        described_class.replace(path, 'text')
      end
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

        it('makes the folder, writes, then renames') do
          described_class.save(path, data)
        end
      end
    end

    describe '.write' do
      subject(:written) { described_class.write(path, 'text') }

      let(:target) { path }
      let(:folder) { File.dirname(target) }
      let(:writable) { true }
      let(:temp) { "#{target}.tmp.#{$$}" }
      let(:stat) { Object.new }

      before do
        stub(stat).mode { 0o100640 }
        stub(File).realpath(path) { target }
        stub(File).stat(target) { stat }
        stub(File).writable?(target) { writable }
        stub(File).writable?(folder) { true }
        stub(File).chmod
      end

      context 'when the file is there' do
        before do
          stub(File).file?(path) { true }
          stub(File).file?(temp) { false }
          dont_allow(File).write(path, anything)
          mock(File).write(temp, 'text', perm: 0o640).ordered
          mock(File).rename(temp, target).ordered
        end

        it('never writes into the file itself') { written }
        it('keeps the mode') { mock(File).chmod(0o640, temp); written }

        context 'when the file is a link' do
          let(:target) { '/real/off.json' }

          it('changes the target of a link') { written }
        end
      end

      context 'when the file is not writable' do
        let(:writable) { false }
        let(:refused) { raise_error(Files::Refused, /off/) }

        before { stub(File).file?(path) { true } }

        it('refuses a file it cannot write') { expect { written }.to refused }
      end

      context 'when there is no file' do
        before do
          stub(File).file?(path) { false }
          mock(File).write(path, 'text')
        end

        it('writes a new file as it is') { written }
      end
    end

    describe '.append' do
      before { mock(File).write(path, 'text', mode: 'a') }

      it('appends to the file') { described_class.append(path, 'text') }
    end

    describe '.broken' do
      it('gives the JSON parse error') do
        expect(Files::Broken).to eq(JSON::ParserError)
      end
    end

    describe '.refused' do
      it('gives the access error') do
        expect(Files::Refused).to eq(Errno::EACCES)
      end
    end

    describe '.gone' do
      it('gives the missing file error') do
        expect(Files::Gone).to eq(Errno::ENOENT)
      end
    end

    describe '.directory?' do
      subject(:directory) { described_class.directory?('/fixture') }

      before { mock(Dir).exist?('/fixture') { true } }

      it('asks Dir.exist?') { expect(directory).to be true }
    end

    describe '.real' do
      before do
        stub(File).realpath('/link') { '/real' }
        stub(File).realpath('/gone') { raise Errno::ENOENT }
      end

      subject(:real) { described_class.real(path) }

      let(:path) { '/link' }

      it('gives the real path') { expect(real).to eq '/real' }

      context 'when the path is gone' do
        let(:path) { '/gone' }

        it('gives nil') { expect(real).to be_nil }
      end
    end

    describe '.mktmpdir' do
      before { mock(Dir).mktmpdir('claude') { 'folder' } }

      it('gives the temp folder') do
        expect(described_class.mktmpdir('claude')).to eq('folder')
      end
    end

    describe '.tempfile' do
      before { mock(Tempfile).create('claude') { 'made' } }

      it('gives the temp file') do
        expect(described_class.tempfile('claude')).to eq('made')
      end
    end

    describe '.read' do
      before { mock(File).read('/fixture/a') { 'a' } }

      it('gives the call to File') do
        expect(described_class.read('/fixture/a')).to eq('a')
      end
    end

    describe '.glob' do
      subject(:glob) { described_class.glob('*') }

      before { mock(Dir).glob('*') { [] } }

      it('gives the call to Dir') { expect(glob).to eq([]) }
    end

    describe '.mv' do
      before { mock(FileUtils).mv('/a', '/b') }

      it('gives the call to FileUtils') { described_class.mv('/a', '/b') }
    end

    describe '.cp' do
      subject(:copy) { described_class.cp('/a', '/b') }

      before { mock(FileUtils).cp('/a', '/b') { :copied } }

      it('gives the copy') { expect(copy).to eq(:copied) }
    end

    describe '.rm_rf' do
      before { mock(FileUtils).rm_rf('/a') }

      it('gives the call to FileUtils') { described_class.rm_rf('/a') }
    end

    describe '.mtime' do
      before { mock(File).mtime('/a') { :time } }

      it('gives the time') { expect(described_class.mtime('/a')).to eq(:time) }
    end

    describe '.file?' do
      subject(:regular) { described_class.file?('/a') }

      before { mock(File).file?('/a') { true } }

      it('asks File for a file') { expect(regular).to be true }
    end

    describe '.data' do
      subject(:parsed) { described_class.data(text) }

      context 'when there is no text' do
        let(:text) { nil }

        it('gives nil for no text') { expect(parsed).to be_nil }
      end

      context 'when the text is broken JSON' do
        let(:text) { '{' }

        it('gives nil for broken JSON') { expect(parsed).to be_nil }
      end

      context 'when the text is JSON null' do
        let(:text) { 'null' }

        it('gives nil for JSON null') { expect(parsed).to be_nil }
      end

      context 'when the text is JSON' do
        let(:text) { '{"a":1}' }

        it('gives the parsed JSON') { expect(parsed).to eq(data) }
      end
    end

    describe '.digest' do
      let(:hex) { Digest::SHA1.hexdigest('plum') }

      subject(:digest) { described_class.digest('plum') }

      it('gives the hex digest') { expect(digest).to eq(hex) }
    end

    describe '.entries' do
      subject(:names) { described_class.entries('/fixture') }

      context 'when there is no folder' do
        before { stub(Dir).children('/fixture') { raise Errno::ENOENT } }

        it('gives no names') { expect(names).to eq([]) }
      end

      context 'when the folder is there' do
        before { stub(Dir).children('/fixture') { ['a'] } }

        it('gives the names') { expect(names).to eq(['a']) }
      end
    end

    describe '.seen' do
      subject(:seen) { described_class.seen('/fixture/a') }

      context 'when there is no file' do
        before { stub(File).stat('/fixture/a') { raise Errno::ENOENT } }

        it('gives nil') { expect(described_class.seen('/fixture/a')).to be_nil }
      end

      context 'when the file is there' do
        before { stub(File).stat('/fixture/a') { :stat } }

        it('gives the stat') { expect(seen).to eq(:stat) }
      end
    end

    describe '.all' do
      subject(:hidden) { described_class.all('*') }

      before { mock(Dir).glob('*', File::FNM_DOTMATCH) { ['.a'] } }

      it('gives the hidden files too') { expect(hidden).to eq(['.a']) }
    end

    describe '.open_lock' do
      let(:lock) { '/a.lock' }
      let(:flags) { File::RDWR | File::CREAT }

      subject(:opened) { described_class.open_lock(lock) }

      context 'without a block' do
        before { mock(File).open(lock, flags) { :file } }

        it('opens for update') { expect(opened).to eq(:file) }
      end

      context 'with a block' do
        before { stub(File).open(lock, flags) { |*, &block| block.call(:io) } }

        it('yields the file') do
          expect(described_class.open_lock(lock, &:itself)).to eq(:io)
        end
      end

      context 'when the file cannot be opened' do
        before { stub(File).open(lock, flags) { raise Errno::ENOENT } }

        it('raises') { expect { opened }.to raise_error(Errno::ENOENT) }
      end
    end

    describe '.lock' do
      let(:file) { Object.new }

      context 'when the lock is free' do
        before { mock(file).flock(File::LOCK_EX) { 0 } }

        it('takes the lock') { described_class.lock(file) }
      end

      context 'when flock fails' do
        before { stub(file).flock(File::LOCK_EX) { raise Errno::ENOLCK } }

        it('raises') do
          expect { described_class.lock(file) }.to raise_error(Errno::ENOLCK)
        end
      end
    end

    describe '.try_lock' do
      let(:file) { Object.new }
      let(:flags) { File::LOCK_EX | File::LOCK_NB }

      context 'when the lock is free' do
        before { stub(file).flock(flags) { 0 } }

        it('takes the lock') { expect(described_class.try_lock(file)).to eq(0) }
      end

      context 'when the lock is held' do
        before { stub(file).flock(flags) { false } }

        it('gives false') { expect(described_class.try_lock(file)).to be false }
      end
    end

    describe '.lock_within' do
      let(:file) { Object.new }

      subject(:locked) { described_class.lock_within(file, 2) }

      context 'when the lock is free' do
        before do
          mock(Clock).timeout(2) { |&block| block.call }
          stub(file).flock(File::LOCK_EX) { 0 }
        end

        it('takes the lock in time') { expect(locked).to eq(0) }
      end

      context 'when the time runs out' do
        before { stub(Clock).timeout(2) { raise Timeout::Error } }

        it('gives nil') { expect(locked).to be_nil }
      end

      context 'when flock fails' do
        before do
          stub(Clock).timeout(2) { |&block| block.call }
          stub(file).flock(File::LOCK_EX) { raise Errno::ENOLCK }
        end

        it('gives nil') { expect(locked).to be_nil }
      end

      context 'when flock is not supported' do
        before do
          stub(Clock).timeout(2) { |&block| block.call }
          stub(file).flock(File::LOCK_EX) { raise Errno::EOPNOTSUPP }
        end

        it('gives nil') { expect(locked).to be_nil }
      end
    end
  end
end
