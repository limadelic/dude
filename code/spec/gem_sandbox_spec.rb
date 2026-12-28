require_relative '../features/support/run/gem_sandbox'

module GemSandbox
  RSpec.describe GemSandbox do
    let(:env) { { 'LANG' => 'C' } }
    let(:ok) { Object.new }
    let(:failed) { Object.new }
    let(:ask_failed) do
      'ruby -rtmpdir -e puts Dir.home, Dir.tmpdir, Gem.bindir failed: boom'
    end
    let(:answers) do
      [
        ['HOME', '/r/h'], ['GEM_HOME', '/r/gh'],
        ['GEM_PATH', '/r/gp1'], ['GEM_PATH', '/r/gp2'],
        ['Gem.bindir', '/r/b'], ['TMPDIR', '/r/t']
      ]
    end
    let(:ruby_cmd) { ['ruby', '-rtmpdir', '-e', RUBY_ASKS] }
    let(:defaults) do
      {
        home: '/r/h', gem_home: '/r/gh', bin: '/r/b', tmp: '/r/t',
        gem_path: '/r/gp1:/r/gp2'
      }
    end

    before do
      stub(ok).success? { true }
      stub(Bundler).with_unbundled_env { |&block| block.call }
      stub(File).exist?('/') { false }
      stub(File).exist?('/r') { false }
      stub(File).exist?('/r/h') { false }
      stub(File).exist?('/r/t') { false }
      stub(File).exist?('/r/b') { false }
      stub(File).exist?('/r/gh') { false }
      stub(File).exist?('/r/gp1') { false }
      stub(File).exist?('/r/gp2') { false }
      stub(File).exist?('/x') { false }
      stub(File).exist?('/x/h') { false }
      stub(File).exist?('/x/t') { false }
      stub(File).exist?('/x/b') { false }
      stub(File).exist?('/x/gh') { false }
      stub(File).exist?('/x/gp2') { false }
      stub(File).exist?('/rz') { false }
      stub(File).exist?('/rz/h') { false }
    end

    def mock_ask(cmd, out)
      mock(Open3).capture3(env, *cmd) { [out, '', ok] }
    end

    def mock_asks(over = {})
      paths = defaults.merge(over)
      mock_ask(ruby_cmd, "#{paths[:home]}\n#{paths[:tmp]}\n#{paths[:bin]}\n")
      mock_ask(%w[gem env home], "#{paths[:gem_home]}\n")
      mock_ask(%w[gem env gempath], "#{paths[:gem_path]}\n")
    end

    def check = GemSandbox.check!(env, '/r')

    describe '.ask' do
      before do
        mock(Bundler).with_unbundled_env { |&block| block.call }
        mock(Open3).capture3(env, 'ls') { ['a', '', ok] }
      end

      it 'runs the command in the unbundled env' do
        expect(GemSandbox.ask(env, 'ls')).to eq(['a'])
      end
    end

    describe '.answers' do
      context 'with the sandbox paths' do
        before { mock_asks }

        it 'lists the homes, paths, bin and tmp' do
          expect(GemSandbox.answers(env)).to eq(answers)
        end
      end

      context 'when a command fails' do
        before do
          stub(failed).success? { false }
          mock(Open3).capture3(env, *ruby_cmd) { ['', 'boom', failed] }
        end

        it 'raises the command and its error' do
          expect { GemSandbox.answers(env) }.to raise_error(ask_failed)
        end
      end
    end

    describe '.check!' do
      context 'with the sandbox paths' do
        before { mock_asks }

        it 'passes when every path is under the root' do
          expect(check).to eq(answers)
        end
      end

      context 'with a HOME outside the root' do
        before { mock_asks(home: '/x/h') }

        it 'raises that HOME is not under the root' do
          expect { check }.to raise_error('HOME is not under /r: /x/h')
        end
      end

      context 'with a GEM_HOME outside the root' do
        before { mock_asks(gem_home: '/x/gh') }

        it 'raises that GEM_HOME is not under the root' do
          expect { check }.to raise_error('GEM_HOME is not under /r: /x/gh')
        end
      end

      context 'with a GEM_PATH entry outside the root' do
        before { mock_asks(gem_path: '/r/gp1:/x/gp2') }

        it 'raises on a GEM_PATH outside the root' do
          expect { check }.to raise_error('GEM_PATH is not under /r: /x/gp2')
        end
      end

      context 'with Gem.bindir outside the root' do
        before { mock_asks(bin: '/x/b') }

        it 'raises on Gem.bindir outside the root' do
          expect { check }.to raise_error('Gem.bindir is not under /r: /x/b')
        end
      end

      context 'with TMPDIR outside the root' do
        before { mock_asks(tmp: '/x/t') }

        it 'raises on TMPDIR outside the root' do
          expect { check }.to raise_error('TMPDIR is not under /r: /x/t')
        end
      end

      context 'with a sibling folder named like the root' do
        before { mock_asks(home: '/rz/h') }

        it 'raises on a sibling folder named like the root' do
          expect { check }.to raise_error('HOME is not under /r: /rz/h')
        end
      end

      context 'with an empty gem env home' do
        before do
          mock_ask(ruby_cmd, "/r/h\n/r/t\n/r/b\n")
          mock_ask(%w[gem env home], '')
          mock_ask(%w[gem env gempath], "/r/gp1\n")
          stub(File).exist?('') { false }
          stub(File).exist?('.') { false }
        end

        it 'raises on an empty GEM_HOME' do
          expect { check }.to raise_error('GEM_HOME is not under /r: ')
        end
      end

      context 'with a HOME link out of the root' do
        before do
          mock_asks(home: '/r/link')
          stub(File).exist?('/r/link') { true }
          stub(File).realpath('/r/link') { '/x/link' }
        end

        it 'raises on the real path, not the link' do
          expect { check }.to raise_error('HOME is not under /r: /r/link')
        end
      end
    end
  end
end
