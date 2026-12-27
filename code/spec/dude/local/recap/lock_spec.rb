require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/lock'

describe Dude::Local::Recap::Lock do
  include RR::DSL

  let(:path) { '/h/session.clean.lock' }
  let(:flags) { File::RDWR | File::CREAT }
  let(:files) { Object.new }
  let(:folders) { Object.new }
  let(:timer) { Object.new }
  let(:file) { Object.new }
  let(:work) { Object.new }
  let(:sut) { described_class.new(path, 0.2, files:, folders:, timer:) }
  let(:outcome) { sut.call { :ok } }

  describe '#call' do
    context 'when the folder of the path is not there' do
      before do
        mock(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { 0 }
        stub(file).close
      end

      it('makes the folder') { expect(outcome).to eq(:ok) }
    end

    context 'when the lock file is opened' do
      before do
        stub(folders).mkdir_p('/h')
        mock(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { 0 }
        stub(file).close
      end

      it('opens the lock file of the path') { expect(outcome).to eq(:ok) }
    end

    context 'when the path is another one' do
      let(:other) { '/h/other.clean.lock' }
      let(:sut) { described_class.new(other, 0.2, files:, folders:, timer:) }

      before do
        stub(folders).mkdir_p('/h')
        mock(files).open(other, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { 0 }
        stub(file).close
      end

      it('opens the lock file of that path') { expect(outcome).to eq(:ok) }
    end

    context 'when the lock is taken' do
      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        mock(file).flock(File::LOCK_EX) { 0 }
        stub(file).close
      end

      it('takes the lock with LOCK_EX') { expect(outcome).to eq(:ok) }
    end

    context 'when the lock is done' do
      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { 0 }
        mock(file).close
      end

      it('closes the lock file') { expect(outcome).to eq(:ok) }
    end

    context 'when no limit is given' do
      let(:sut) { described_class.new(path, files:, folders:, timer:) }

      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        mock(timer).timeout(5) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { 0 }
        stub(file).close
      end

      it('times the lock at five seconds') { expect(outcome).to eq(:ok) }
    end

    context 'when a limit is given' do
      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        mock(timer).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { 0 }
        stub(file).close
      end

      it('times the lock at the given limit') { expect(outcome).to eq(:ok) }
    end

    context 'when the lock file cannot be opened' do
      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { raise Errno::ENOTDIR }
      end

      it('runs the block after ENOTDIR on open') { expect(outcome).to eq(:ok) }
    end

    context 'when the timer gives up' do
      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { raise Timeout::Error }
        stub(file).close
      end

      it('runs the block when timer raises') { expect(outcome).to eq(:ok) }
    end

    context 'when the timer gives up and the block runs' do
      let(:outcome) { sut.call { work.run } }

      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { raise Timeout::Error }
        stub(file).close
        mock(work).run { :ok }
      end

      it('runs the block once after a timeout') { expect(outcome).to eq(:ok) }
    end

    context 'when flock raises ENOLCK' do
      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { raise Errno::ENOLCK }
        stub(file).close
      end

      it('runs the block after ENOLCK') { expect(outcome).to eq(:ok) }
    end

    context 'when flock raises EOPNOTSUPP' do
      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { raise Errno::EOPNOTSUPP }
        stub(file).close
      end

      it('runs the block after EOPNOTSUPP') { expect(outcome).to eq(:ok) }
    end

    context 'when the block raises' do
      let(:outcome) { sut.call { work.run } }

      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { 0 }
        stub(file).close
        mock(work).run { raise Errno::EIO }
      end

      it('passes EIO up') { expect { outcome }.to raise_error(Errno::EIO) }
    end

    context 'when the block runs' do
      let(:outcome) { sut.call { work.run } }

      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { 0 }
        stub(file).close
        mock(work).run { :ok }
      end

      it('runs the block once') { expect(outcome).to eq(:ok) }
    end

    context 'when the block runs after the lock is taken' do
      let(:outcome) { sut.call { work.run } }

      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        mock(file).flock(File::LOCK_EX) { 0 }.ordered
        mock(work).run { :ok }.ordered
        stub(file).close
      end

      it('runs the block after the lock') { expect(outcome).to eq(:ok) }
    end

    context 'when the lock stays until the block ends' do
      let(:outcome) { sut.call { work.run } }

      before do
        stub(folders).mkdir_p('/h')
        mock(files).open(path, flags) do |&block|
          block ? block.call(file) : file
        end
        stub(timer).timeout(0.2) { |&block| block.call }
        mock(file).flock(File::LOCK_EX) { 0 }.ordered
        mock(work).run { :ok }.ordered
        mock(file).close.ordered
      end

      it('closes the lock file after the block') { expect(outcome).to eq(:ok) }
    end

    context 'with the default files' do
      let(:sut) { described_class.new(path, 0.2, folders:, timer:) }

      before do
        stub(folders).mkdir_p('/h')
        mock(File).open(path, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { 0 }
        stub(file).close
      end

      it('opens the lock file with File') { expect(outcome).to eq(:ok) }
    end

    context 'with the default folders' do
      let(:sut) { described_class.new(path, 0.2, files:, timer:) }

      before do
        mock(FileUtils).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        stub(timer).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { 0 }
        stub(file).close
      end

      it('makes the folder with FileUtils') { expect(outcome).to eq(:ok) }
    end

    context 'with the default timer' do
      let(:sut) { described_class.new(path, 0.2, files:, folders:) }

      before do
        stub(folders).mkdir_p('/h')
        stub(files).open(path, flags) { file }
        mock(Timeout).timeout(0.2) { |&block| block.call }
        stub(file).flock(File::LOCK_EX) { 0 }
        stub(file).close
      end

      it('times the lock with Timeout') { expect(outcome).to eq(:ok) }
    end
  end

  describe '.key' do
    let(:key) { described_class.key(path, files:) }
    let(:relative) { described_class.key('a.lock', files:) }
    let(:expanded) { File.expand_path('a.lock') }
    let(:dir) { '/u/.claude/dude/locks/' }
    let(:digest) { '08a1635eb33301c4d1a09f0b321df2a1aab7bca4.lock' }
    let(:expected) { dir + 'd06a6f9522fb0e07cd5945f511d318f087d0b0b8.lock' }

    before { stub(Dir).home { '/u' } }

    context 'when realpath fails' do
      before { stub(files).realpath(path) { raise Errno::EACCES } }

      it('keys the expanded path') { expect(key).to eq(expected) }
    end

    context 'when the key is made' do
      before { stub(files).realpath(path) { path } }

      it('keys a path that is its own realpath') { expect(key).to eq(expected) }
    end

    context 'when realpath fails for a relative path' do
      let(:target) { described_class.key(expanded, files:) }

      before { stub(files).realpath(expanded) { raise Errno::EACCES } }

      it('keys a relative path as absolute') { expect(relative).to eq(target) }
    end

    context 'when realpath gives the target' do
      before { stub(files).realpath(path) { '/r/session.clean.lock' } }

      it('keys the target') { expect(key).to eq(dir + digest) }
    end

    context 'when the path is a link' do
      let(:link) { described_class.key('/h/link.clean.lock', files:) }

      before do
        stub(files).realpath('/h/link.clean.lock') { path }
        stub(files).realpath(path) { path }
      end

      it('keys a link as its target') { expect(link).to eq(key) }
    end

    context 'when the path is relative' do
      before { stub(files).realpath(expanded) { '/r/session.clean.lock' } }

      it('expands the path first') { expect(relative).to eq(dir + digest) }
    end

    context 'when two paths are given' do
      let(:other) { described_class.key('/h/other.clean.lock', files:) }

      before do
        stub(files).realpath('/h/other.clean.lock') { '/h/other.clean.lock' }
        stub(files).realpath(path) { path }
      end

      it('gives two paths two lock files') { expect(key).not_to eq(other) }
    end

    context 'with the default files' do
      let(:bare) { described_class.key(path) }

      before { mock(File).realpath(path) { path } }

      it('keys the path with File') { expect(bare).to eq(expected) }
    end
  end
end
