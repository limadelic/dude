module Spec
  module Path
    describe Host do
      let(:env) { { 'HOME' => '/h' } }

      describe '.mktmpdir' do
        subject(:act) { described_class.mktmpdir('guard') }

        before { mock(Dir).mktmpdir('guard') { '/tmp/g1' } }

        it('makes a temp dir') { expect(act).to eq '/tmp/g1' }
      end

      describe '.files' do
        subject(:act) { described_class.files('/d') }

        before do
          mock(Dir).glob('/d/**/*') { ['/d/a', '/d/sub'] }
          stub(File).file?('/d/a') { true }
          stub(File).file?('/d/sub') { false }
        end

        it('lists only the plain files') { expect(act).to eq ['/d/a'] }
      end

      describe '.binread' do
        subject(:act) { described_class.binread('/p') }

        before { mock(File).binread('/p') { 'bytes' } }

        it('reads the bytes') { expect(act).to eq 'bytes' }
      end

      describe '.read' do
        subject(:act) { described_class.read('/p') }

        context 'when the file is there' do
          before do
            stub(File).exist?('/p') { true }
            mock(File).read('/p') { 'text' }
          end

          it('reads the text') { expect(act).to eq 'text' }
        end

        context 'when the file is not there' do
          before do
            stub(File).exist?('/p') { false }
            dont_allow(File).read
          end

          it('gives an empty text') { expect(act).to eq '' }
        end
      end

      describe '.script' do
        subject(:act) { described_class.script('/p', 'echo') }

        before do
          mock(File).write('/p', 'echo') { 4 }
          mock(File).chmod(0o755, '/p') { 1 }
        end

        it('writes and makes it executable') { expect(act).to eq 1 }
      end

      describe '.remove' do
        subject(:act) { described_class.remove('/p') }

        before { mock(FileUtils).rm_rf('/p') { ['/p'] } }

        it('removes the path') { expect(act).to eq ['/p'] }
      end

      describe '.which' do
        subject(:act) { described_class.which('zsh', '/a:/b') }

        context 'when an executable file is in the path' do
          before do
            stub(File).executable?('/a/zsh') { false }
            stub(File).executable?('/b/zsh') { true }
          end

          it('gives the executable') { expect(act).to eq '/b/zsh' }
        end

        context 'when two executables are in the path' do
          before do
            stub(File).executable?('/a/zsh') { true }
            dont_allow(File).executable?('/b/zsh')
          end

          it('gives the first one') { expect(act).to eq '/a/zsh' }
        end

        context 'when the file is there but not executable' do
          subject(:act) { described_class.which('zsh', '/a') }

          before { stub(File).executable?('/a/zsh') { false } }

          it('gives an empty path') { expect(act).to eq '' }
        end

        context 'when no file is there' do
          subject(:act) { described_class.which('zsh', '/a') }

          before { stub(File).executable?('/a/zsh') { false } }

          it('gives an empty path') { expect(act).to eq '' }
        end
      end

      describe '.shell' do
        subject(:act) { described_class.shell(env, *argv) }

        let(:argv) { ['zsh', '-ic', 'x'] }

        before { mock(Dude::Shell).capture3(env, *argv) { ['out', 'e', nil] } }

        it('gives the stdout') { expect(act).to eq 'out' }
      end

      describe '.at_exit' do
        subject(:act) { described_class.at_exit { 'done' } }

        let(:exits) { [] }

        context 'when the block is registered' do
          before do
            mock(Kernel).at_exit { |&block| exits << block }
            act
          end

          it('keeps the block') { expect(exits.map(&:call)).to eq ['done'] }
        end

        context 'when the kernel calls the block' do
          before { mock(Kernel).at_exit { |&block| block.call } }

          it('gives the value of the block') { expect(act).to eq 'done' }
        end
      end
    end
  end
end
