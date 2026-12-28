require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/local/recap/lock'

module Dude
  module Local
    module Recap
      describe Lock do
        let(:path) { '/h/session.clean.lock' }
        let(:file) { Object.new }
        let(:work) { Object.new }
        let(:sut) { described_class.new(path, 0.2) }
        let(:outcome) { sut.call { :ok } }

        describe '#call' do
          context 'when the folder of the path is not there' do
            before do
              mock(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              stub(files).lock_within(file, 0.2)
              stub(file).close
            end

            it('makes the folder') { expect(outcome).to eq(:ok) }
          end

          context 'when the lock file is opened' do
            before do
              stub(files).mkdir_p('/h')
              mock(files).open_lock(path) { file }
              stub(files).lock_within(file, 0.2)
              stub(file).close
            end

            it('opens the lock file of the path') { expect(outcome).to eq(:ok) }
          end

          context 'when the path is another one' do
            let(:other) { '/h/other.clean.lock' }
            let(:sut) { described_class.new(other, 0.2) }

            before do
              stub(files).mkdir_p('/h')
              mock(files).open_lock(other) { file }
              stub(files).lock_within(file, 0.2)
              stub(file).close
            end

            it('opens the lock file of that path') do
              expect(outcome).to eq(:ok)
            end
          end

          context 'when the lock is taken' do
            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              mock(files).lock_within(file, 0.2)
              stub(file).close
            end

            it('takes the lock with LOCK_EX') { expect(outcome).to eq(:ok) }
          end

          context 'when the lock is done' do
            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              stub(files).lock_within(file, 0.2)
              mock(file).close
            end

            it('closes the lock file') { expect(outcome).to eq(:ok) }
          end

          context 'when no limit is given' do
            let(:sut) { described_class.new(path) }

            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              mock(files).lock_within(file, 5)
              stub(file).close
            end

            it('times the lock at five seconds') { expect(outcome).to eq(:ok) }
          end

          context 'when a limit is given' do
            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              mock(files).lock_within(file, 0.2)
              stub(file).close
            end

            it('times the lock at the given limit') do
              expect(outcome).to eq(:ok)
            end
          end

          context 'when the lock file cannot be opened' do
            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) do
                raise SystemCallError.new('lock', 20)
              end
            end

            it('runs the block after ENOTDIR on open') do
              expect(outcome).to eq(:ok)
            end
          end

          context 'when the timer gives up' do
            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              stub(files).lock_within(file, 0.2)
              stub(file).close
            end

            it('runs the block when the lock fails') do
              expect(outcome).to eq(:ok)
            end
          end

          context 'when the timer gives up and the block runs' do
            let(:outcome) { sut.call { work.run } }

            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              stub(files).lock_within(file, 0.2)
              stub(file).close
              mock(work).run { :ok }
            end

            it('runs the block once after a timeout') do
              expect(outcome).to eq(:ok)
            end
          end

          context 'when flock raises ENOLCK' do
            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              stub(file).flock(anything) do
                raise SystemCallError.new('lock', 77)
              end
              stub(file).close
            end

            it('runs the block after ENOLCK') { expect(outcome).to eq(:ok) }
          end

          context 'when flock raises EOPNOTSUPP' do
            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              stub(file).flock(anything) do
                raise SystemCallError.new('lock', 102)
              end
              stub(file).close
            end

            it('runs the block after EOPNOTSUPP') { expect(outcome).to eq(:ok) }
          end

          context 'when the block raises' do
            let(:outcome) { sut.call { work.run } }

            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              stub(files).lock_within(file, 0.2)
              stub(file).close
              mock(work).run { raise SystemCallError.new('io', 5) }
            end

            it('passes EIO up') do
              expect { outcome }.to raise_error(SystemCallError)
            end
          end

          context 'when the block runs' do
            let(:outcome) { sut.call { work.run } }

            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              stub(files).lock_within(file, 0.2)
              stub(file).close
              mock(work).run { :ok }
            end

            it('runs the block once') { expect(outcome).to eq(:ok) }
          end

          context 'when the block runs after the lock is taken' do
            let(:outcome) { sut.call { work.run } }

            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              mock(files).lock_within(file, 0.2).ordered
              mock(work).run { :ok }.ordered
              stub(file).close
            end

            it('runs the block after the lock') { expect(outcome).to eq(:ok) }
          end

          context 'when the lock stays until the block ends' do
            let(:outcome) { sut.call { work.run } }

            before do
              stub(files).mkdir_p('/h')
              mock(files).open_lock(path) do |&block|
                block ? block.call(file) : file
              end
              mock(files).lock_within(file, 0.2).ordered
              mock(work).run { :ok }.ordered
              mock(file).close.ordered
            end

            it('closes the lock file after the block') do
              expect(outcome).to eq(:ok)
            end
          end

          context 'with the default files' do
            let(:sut) { described_class.new(path, 0.2) }

            before do
              stub(Files).mkdir_p('/h')
              mock(Files).open_lock(path) { file }
              stub(Files).lock_within(file, 0.2)
              stub(file).close
            end

            it('opens the lock file with File') { expect(outcome).to eq(:ok) }
          end

          context 'with the default folders' do
            let(:sut) { described_class.new(path, 0.2) }

            before do
              mock(Files).mkdir_p('/h')
              stub(Files).open_lock(path) { file }
              stub(Files).lock_within(file, 0.2)
              stub(file).close
            end

            it('makes the folder with FileUtils') { expect(outcome).to eq(:ok) }
          end

          context 'with the default clock' do
            let(:sut) { described_class.new(path, 0.2) }

            before do
              stub(files).mkdir_p('/h')
              stub(files).open_lock(path) { file }
              mock(Clock).timeout(0.2) { |&block| block.call }
              stub(file).flock(anything) { 0 }
              stub(file).close
            end

            it('times the lock with the clock') { expect(outcome).to eq(:ok) }
          end
        end

        describe '.key' do
          let(:key) { described_class.key(path) }
          let(:relative) { described_class.key('a.lock') }
          let(:expanded) { File.expand_path('a.lock') }
          let(:dir) { '/u/.claude/dude/locks/' }
          let(:digest) { '08a1635eb33301c4d1a09f0b321df2a1aab7bca4.lock' }
          let(:expected) do
            dir + 'd06a6f9522fb0e07cd5945f511d318f087d0b0b8.lock'
          end

          before { stub(env).home { '/u' } }

          context 'when realpath fails' do
            before { stub(files).realpath(path) { raise files.refused } }

            it('keys the expanded path') { expect(key).to eq(expected) }
          end

          context 'when the key is made' do
            before { stub(files).realpath(path) { path } }

            it('keys a path that is its own realpath') do
              expect(key).to eq(expected)
            end
          end

          context 'when realpath fails for a relative path' do
            let(:target) { described_class.key(expanded) }

            before { stub(files).realpath(expanded) { raise files.refused } }

            it('keys a relative path as absolute') do
              expect(relative).to eq(target)
            end
          end

          context 'when realpath gives the target' do
            before { stub(files).realpath(path) { '/r/session.clean.lock' } }

            it('keys the target') { expect(key).to eq(dir + digest) }
          end

          context 'when the path is a link' do
            let(:link) { described_class.key('/h/link.clean.lock') }

            before do
              stub(files).realpath('/h/link.clean.lock') { path }
              stub(files).realpath(path) { path }
            end

            it('keys a link as its target') { expect(link).to eq(key) }
          end

          context 'when the path is relative' do
            before do
              stub(files).realpath(expanded) { '/r/session.clean.lock' }
            end

            it('expands the path first') do
              expect(relative).to eq(dir + digest)
            end
          end

          context 'when two paths are given' do
            let(:other) { described_class.key('/h/other.clean.lock') }

            before do
              stub(files).realpath('/h/other.clean.lock') do
                '/h/other.clean.lock'
              end
              stub(files).realpath(path) { path }
            end

            it('gives two paths two lock files') do
              expect(key).not_to eq(other)
            end
          end

          context 'with the default files' do
            let(:bare) { described_class.key(path) }

            before { mock(Files).realpath(path) { path } }

            it('keys the path with File') { expect(bare).to eq(expected) }
          end
        end
      end
    end
  end
end
