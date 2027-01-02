module Spec
  module Path
    describe Guard do
      def kernel_abort(message, &action)
        expect do
          expect { action.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output(message).to_stderr
      end

      let(:names) { %w[open claude security xdg-open] }
      let(:mark) { rand.to_s }
      let(:home) { "/fake/#{mark}/home" }
      let(:bin) { "/fake/#{mark}/bin" }
      let(:other) { "/fake/#{mark}/other" }
      let(:second) { "/fake/#{mark}/second" }
      let(:real) { "/fake/#{mark}/real" }
      let(:stubs) { "/fake/#{mark}/stubs" }
      let(:sys) { '/usr/bin' }
      let(:env) { { 'HOME' => home, 'ZDOTDIR' => home } }
      let(:bin_env) { env.merge('PATH' => "#{bin}:#{sys}:/bin") }
      let(:stub_env) { env.merge('PATH' => "#{stubs}:#{bin}:#{sys}:/bin") }
      let(:claude_stub) { in_dir(bin).tap { |p| p[1] = "#{stubs}/claude" } }
      let(:open_line) { File.join(sys, 'open') }
      let(:real_open) { [open_line, *in_dir(bin).drop(1)] }

      def in_dir(dir)
        names.map { |name| File.join(dir, name) }
      end

      def bin_found(dir, found)
        found.to_h { |name| [name, File.join(dir, name)] }
      end

      def stub_which(path, found)
        names.each do |name|
          stub(Host).which(name, path) { found.fetch(name, '') }
        end
      end

      def quiet(&action)
        result = nil
        screen_of { expect { result = action.call }.not_to raise_error }
        result
      end

      context 'when the names resolve in the false bin' do
        let(:act) { described_class.check([bin], bin_env) }

        before do
          mock(Lookup).find(['zsh', '-ic'], bin_env, names) do
            bin_found(bin, names)
          end
        end

        it('passes') { expect(quiet { act }).to eq(names) }
      end

      context 'when the names resolve in the second folder' do
        let(:act) { described_class.check([bin, second], bin_env) }

        before do
          mock(Lookup).find(['zsh', '-ic'], bin_env, names) do
            bin_found(second, names)
          end
        end

        it('passes') { expect(quiet { act }).to eq(names) }
      end

      context 'when a name resolves to a test stub in an allowed folder' do
        let(:act) { described_class.check([stubs, bin], stub_env) }

        before do
          mock(Lookup).find(['zsh', '-ic'], stub_env, names) do
            names.zip(claude_stub).to_h
          end
        end

        it('passes') { expect(quiet { act }).to eq(names) }
      end

      context 'when there is no zsh' do
        let(:act) { described_class.check_shells([bin], bin_env) }

        before do
          stub_which(bin_env['PATH'], bin_found(bin, names))
          stub(Host).which('zsh', bin_env['PATH']) { '' }
          dont_allow(Lookup).find
        end

        it('skips the zsh probes') { quiet { act } }
      end

      context 'when zsh is there' do
        let(:act) { described_class.check_shells([bin], bin_env) }

        before do
          stub_which(bin_env['PATH'], bin_found(bin, names))
          stub(Host).which('zsh', bin_env['PATH']) { '/bin/zsh' }
          mock(Lookup).find(['zsh', '-ic'], bin_env, names) do
            bin_found(bin, names)
          end
          mock(Lookup).find(['zsh', '-c'], bin_env, names) do
            bin_found(bin, names)
          end
        end

        it('runs both probes') { quiet { act } }
      end

      context 'when the env has no PATH' do
        let(:act) { described_class.path_check([bin], {}) }

        before { stub_which(ENV.fetch('PATH'), bin_found(bin, names)) }

        it('searches the process PATH') { quiet { act } }
      end

      context 'when a run ends' do
        let(:act) { described_class.remove(['/fake/folder']) }

        before { mock(Host).remove('/fake/folder') }

        it('removes the made-up folders') { quiet { act } }
      end

      context 'when a run ends with two folders' do
        let(:act) { described_class.remove(['/fake/a', '/fake/b']) }

        before do
          mock(Host).remove('/fake/a')
          mock(Host).remove('/fake/b')
        end

        it('removes both made-up folders') { quiet { act } }
      end

      context 'when the bins go first in the PATH' do
        let(:act) { described_class.path_with([bin, other], sys) }
        let(:want) { "#{bin}:#{other}:#{sys}" }

        it('puts the false bins first') { expect(act).to eq(want) }
      end

      Guard::NAMES.each do |name|
        context "when #{name} is not in the false bin" do
          let(:act) { described_class.path_check([bin], bin_env) }
          let(:msg) do
            "path guard: process runs #{name} from nothing, " \
              "not #{bin}/#{name}\n"
          end

          before do
            stub_which(bin_env['PATH'], bin_found(bin, names - [name]))
          end

          it('refuses') { kernel_abort(msg) { act } }
        end
      end

      context 'when a name is in neither folder' do
        let(:act) { described_class.path_check([bin, other], bin_env) }
        let(:msg) do
          "path guard: process runs open from nothing, " \
            "not #{bin}/open or #{other}/open\n"
        end

        before { stub_which(bin_env['PATH'], {}) }

        it('refuses') { kernel_abort(msg) { act } }
      end

      context 'when the login shell resolves a name outside the false bin' do
        let(:act) { described_class.check([bin], bin_env) }

        before do
          mock(Lookup).find(['zsh', '-ic'], bin_env, names) do
            names.zip(real_open).to_h
          end
        end

        let(:msg) do
          "path guard: zsh runs open from #{sys}/open, not #{bin}/open\n"
        end

        it('refuses') { kernel_abort(msg) { act } }
      end

      context 'when the zshrc of another home puts a real folder first' do
        let(:act) { described_class.check([bin], other_env) }
        let(:other_env) { bin_env.merge('HOME' => other) }
        let(:msg) do
          "path guard: zsh runs open from #{real}/open, not #{bin}/open\n"
        end

        before do
          mock(Lookup).find(['zsh', '-ic'], other_env, names) do
            bin_found(real, names)
          end
        end

        it('refuses') { kernel_abort(msg) { act } }
      end

      context 'when a plain zsh finds the real open' do
        let(:act) { described_class.check([bin], bin_env, %w[-c]) }

        before do
          mock(Lookup).find(['zsh', '-c'], bin_env, names) do
            names.zip(real_open).to_h
          end
        end

        let(:msg) do
          "path guard: zsh runs open from #{sys}/open, not #{bin}/open\n"
        end

        it('refuses') { kernel_abort(msg) { act } }
      end

      context 'when the scan finds nothing' do
        let(:act) { described_class.scan }

        before { mock(Scan).hits(Guard::ROOT) { [] } }

        it('passes') { quiet { act } }
      end

      describe 'the install of the guard' do
        let(:act) { described_class.install }
        let(:claude) { "/fake/#{mark}/claude" }
        let(:new_path) { "#{bin}:#{claude}:#{sys}" }

        def stub_path
          stub(ENV).fetch('PATH') { sys }
          mock(ENV).[]=('PATH', new_path)
        end

        def stub_dirs
          stub(Host).mktmpdir('false_bin') { bin }
          stub(Host).mktmpdir('false_claude') { claude }
          stub(Host).mktmpdir('guard_home') { home }
        end

        def script_path(name)
          File.join(name == 'claude' ? claude : bin, name)
        end

        def stub_scripts
          names.each do |name|
            stub(Host).script(script_path(name), Guard::FALSE)
          end
        end

        def stub_names(found, zsh)
          stub_which(sys, found)
          stub(Host).which('zsh', sys) { zsh }
        end

        def stub_setup(found = bin_found(bin, names), zsh = '')
          stub_path
          stub_dirs
          stub_scripts
          stub(Scan).hits(Guard::ROOT) { [] }
          stub_names(found, zsh)
        end

        def stub_install(found = bin_found(bin, names), zsh = '')
          stub_setup(found, zsh)
          stub(Host).at_exit.with_no_args
        end

        context 'when the cleanup runs at the exit' do
          before do
            stub_setup
            stub(Host).at_exit.with_no_args { |&block| block.call }
            mock(Host).remove(bin)
            mock(Host).remove(claude)
            mock(Host).remove(home)
          end

          it('cleans up at the exit') { quiet { act } }
        end

        context 'when the scan and the names are clean' do
          before do
            stub_install
            stub(Scan).hits(Guard::ROOT) { [] }
          end

          it('passes') { quiet { act } }
        end

        context 'when the scan finds a full path' do
          let(:hit) { "lib/run.rb: #{open_line}" }
          let(:msg) do
            "path guard: full path to a guarded command:\n#{hit}\n"
          end

          before do
            stub_install
            mock(Scan).hits(Guard::ROOT) { [hit] }
          end

          it('refuses') { kernel_abort(msg) { act } }
        end

        context 'when the process finds the real open' do
          let(:msg) do
            "path guard: process runs open from #{sys}/open, " \
              "not #{bin}/open or #{claude}/open\n"
          end

          before do
            stub_install(bin_found(bin, names).merge('open' => open_line))
          end

          it('refuses') { kernel_abort(msg) { act } }
        end

        context 'when zsh finds the real open first' do
          let(:msg) do
            "path guard: zsh runs open from #{sys}/open, " \
              "not #{bin}/open or #{claude}/open\n"
          end

          before do
            stub_install(bin_found(bin, names), '/bin/zsh')
            mock(Lookup).find(['zsh', '-ic'], env, names) do
              names.zip(real_open).to_h
            end
          end

          it('refuses') { kernel_abort(msg) { act } }
        end

        context 'when every name gets the refusing script' do
          before do
            stub_install
            names.each do |name|
              mock(Host).script(script_path(name), Guard::FALSE)
            end
          end

          it('writes the refusing script') { quiet { act } }
        end
      end

      describe 'the refusing script' do
        let(:refusal) { "#!/bin/sh\necho \"refused: $0 $*\" >&2\nexit 1\n" }

        it('exits 1 with the refusal') { expect(Guard::FALSE).to eq(refusal) }
      end

      describe 'the root of the scan' do
        let(:code) { File.expand_path('../..', __dir__) }

        it('is the code folder') { expect(Guard::ROOT).to eq(code) }
      end
    end
  end
end
