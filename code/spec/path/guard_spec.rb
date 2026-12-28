module Spec
  module Path
    class Guard
      describe Guard do
        def kernel_abort(message, &action)
          expect do
            expect { action.call }.to raise_error(SystemExit) do |error|
              expect(error.status).to eq(1)
            end
          end.to output(message).to_stderr
        end

        let(:guard) { Guard }
        let(:host) { Host }
        let(:scanner) { Scan }
        let(:open_check) { OpenCheck }
        let(:names) { %w[open claude security xdg-open] }
        let(:mark) { rand.to_s }
        let(:home) { "/fake/#{mark}/home" }
        let(:bin) { "/fake/#{mark}/bin" }
        let(:other) { "/fake/#{mark}/other" }
        let(:second) { "/fake/#{mark}/second" }
        let(:real) { "/fake/#{mark}/real" }
        let(:stubs) { "/fake/#{mark}/stubs" }
        let(:root) { "/fake/#{mark}/root" }
        let(:sys) { '/usr/bin' }
        let(:env) { { 'HOME' => home, 'ZDOTDIR' => home } }
        let(:shell_env) { { 'HOME' => home, 'ZDOTDIR' => nil } }
        let(:other_env) { bin_env.merge('HOME' => other) }
        let(:bin_env) { env.merge('PATH' => "#{bin}:#{sys}:/bin") }
        let(:stub_env) { env.merge('PATH' => "#{stubs}:#{bin}:#{sys}:/bin") }
        let(:claude_stub) { in_dir(bin).tap { |p| p[1] = "#{stubs}/claude" } }
        let(:wrong_env) { env.merge('PATH' => "#{other}:#{sys}:/bin") }
        let(:open_line) { File.join(sys, 'open') }
        let(:xdg_line) { File.join(sys, 'xdg-open') }
        let(:real_open) { [open_line, *in_dir(bin).drop(1)] }
        let(:open_probe) { 'command -v open xdg-open' }
        let(:probe_text) do
          'for n in "$@"; do printf "%s\n" "$(command -v "$n")"; done'
        end

        def in_dir(dir)
          names.map { |name| File.join(dir, name) }
        end

        def bin_found(dir, found)
          found.to_h { |name| [name, File.join(dir, name)] }
        end

        def shape(dir, word = mark)
          "# #{word}\nexport PATH=\"#{dir}:#{sys}:/bin\"\n"
        end

        def probe(paths)
          paths.map { |path| "#{path}\n" }.join
        end

        def stub_rc(dir, zshrc: "# #{mark}\n", zshenv: '')
          stub(host).read("#{dir}/.zshenv") { zshenv }
          stub(host).read("#{dir}/.zshrc") { zshrc }
        end

        def stub_probe(shell_env, flags, paths)
          args = [shell_env, 'zsh', *flags, probe_text, 'guard', *names]
          mock(host).shell(*args) { probe(paths) }
        end

        def stub_open(shell_env, flags, paths)
          mock(host).shell(shell_env, 'zsh', *flags, open_probe) do
            probe(paths)
          end
        end

        def stub_which(path, found)
          names.each do |name|
            stub(host).which(name, path) { found.fetch(name, '') }
          end
        end

        def stub_tree(body, dir = 'lib')
          %w[lib bin spec features].each do |name|
            found = name == dir ? ["#{root}/#{dir}/run.rb"] : []
            stub(host).files("#{root}/#{name}") { found }
          end
          stub(host).binread("#{root}/#{dir}/run.rb") { body }
        end

        def quiet(&action)
          result = nil
          screen_of { expect { result = action.call }.not_to raise_error }
          result
        end

        context 'when the names resolve in the false bin' do
          let(:act) { guard.check([bin], bin_env) }

          before do
            stub_rc(home)
            stub_probe(bin_env, %w[-ic], in_dir(bin))
          end

          it('passes') { expect(quiet { act }).to eq(names) }
        end

        context 'when the names resolve in the second folder' do
          let(:act) { guard.check([bin, second], bin_env) }

          before do
            stub_rc(home)
            stub_probe(bin_env, %w[-ic], in_dir(second))
          end

          it('passes') { expect(quiet { act }).to eq(names) }
        end

        context 'when a name resolves to a test stub in an allowed folder' do
          let(:act) { guard.check([stubs, bin], stub_env) }

          before do
            stub_rc(home)
            stub_probe(stub_env, %w[-ic], claude_stub)
          end

          it('passes') { expect(quiet { act }).to eq(names) }
        end

        context 'when the names are read from zsh' do
          let(:act) { guard.lookup(['zsh', '-ic'], bin_env) }
          let(:want) { bin_found(bin, names) }

          before do
            stub_rc(home)
            stub_probe(bin_env, %w[-ic], in_dir(bin))
          end

          it('reads each path without newline') { expect(act).to eq(want) }
        end

        context 'when there is no zsh' do
          let(:act) { guard.check_shells([bin], bin_env) }

          before do
            stub_which(bin_env['PATH'], bin_found(bin, names))
            stub(host).which('zsh', bin_env['PATH']) { '' }
            dont_allow(host).shell
          end

          it('skips the zsh probes') { quiet { act } }
        end

        context 'when zsh is there' do
          let(:act) { guard.check_shells([bin], bin_env) }

          before do
            stub_which(bin_env['PATH'], bin_found(bin, names))
            stub(host).which('zsh', bin_env['PATH']) { '/bin/zsh' }
            stub_rc(home)
            stub_probe(bin_env, %w[-ic], in_dir(bin))
            stub_probe(bin_env, %w[-c], in_dir(bin))
          end

          it('runs both probes') { quiet { act } }
        end

        context 'when the env has no PATH' do
          let(:act) { guard.path_check([bin], {}) }

          before { stub_which(ENV.fetch('PATH'), bin_found(bin, names)) }

          it('searches the process PATH') { quiet { act } }
        end

        context 'when a run ends' do
          let(:act) { guard.remove(['/fake/folder']) }

          before { mock(host).remove('/fake/folder') }

          it('removes the made-up folders') { quiet { act } }
        end

        context 'when a login shell finds the false open first' do
          let(:act) { open_check.run([bin], shell_env, %w[-lic]) }

          before { stub_open(shell_env, %w[-lic], in_dir(bin).values_at(0, 3)) }

          it('passes') { quiet { act } }
        end

        context 'when a login shell finds the real open first' do
          let(:act) { open_check.run([bin], shell_env, %w[-lic]) }

          let(:paths) { [open_line, "#{bin}/xdg-open"] }
          let(:msg) do
            "path guard: zsh runs open from #{sys}/open, not #{bin}/open"
          end

          before { stub_open(shell_env, %w[-lic], paths) }

          it('stops') { expect { act }.to raise_error(msg) }
        end

        context "when zsh finds no xdg-open" do
          let(:act) { open_check.run([bin], shell_env, %w[-lic]) }

          before { stub_open(shell_env, %w[-lic], [File.join(bin, "open")]) }

          let(:msg) do
            "path guard: zsh runs xdg-open from nothing, not #{bin}/xdg-open"
          end

          it("refuses") { expect { act }.to raise_error(msg) }
        end

        context 'when a run ends with two folders' do
          let(:act) { guard.remove(['/fake/a', '/fake/b']) }

          before do
            mock(host).remove('/fake/a')
            mock(host).remove('/fake/b')
          end

          it('removes both made-up folders') { quiet { act } }
        end

        context 'when the bins go first in the PATH' do
          let(:act) { guard.path_with([bin, other], sys) }
          let(:want) { "#{bin}:#{other}:#{sys}" }

          it('puts the false bins first') { expect(act).to eq(want) }
        end

        NAMES.each do |name|
          context "when #{name} is not in the false bin" do
            let(:act) { guard.path_check([bin], bin_env) }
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
          let(:act) { guard.path_check([bin, other], bin_env) }
          let(:msg) do
            "path guard: process runs open from nothing, " \
              "not #{bin}/open or #{other}/open\n"
          end

          before { stub_which(bin_env['PATH'], {}) }

          it('refuses') { kernel_abort(msg) { act } }
        end

        context 'when the login shell resolves a name outside the false bin' do
          let(:act) { guard.check([bin], bin_env) }

          before do
            stub_rc(home, zshrc: "# #{mark}\nexport PATH=\"#{sys}:/bin\"\n")
            stub_probe(bin_env, %w[-ic], real_open)
          end

          let(:msg) do
            "path guard: zsh runs open from #{sys}/open, not #{bin}/open\n"
          end

          it('refuses') { kernel_abort(msg) { act } }
        end

        context 'when a plain zsh finds the real open' do
          let(:act) { guard.check([bin], bin_env, %w[-c]) }

          before do
            stub_rc(home, zshenv: "export PATH=\"#{sys}:/bin\"\n")
            stub_probe(bin_env, %w[-c], real_open)
          end

          let(:msg) do
            "path guard: zsh runs open from #{sys}/open, not #{bin}/open\n"
          end

          it('refuses') { kernel_abort(msg) { act } }
        end

        context 'when a file has a full path to open' do
          let(:act) { scanner.hits(root) }

          before { stub_tree("#{open_line}\n") }

          it('lists it') do
            expect(act).to eq(["#{root}/lib/run.rb: #{open_line}"])
          end
        end

        context 'when a file has a full path to xdg-open' do
          let(:act) { scanner.hits(root) }

          before { stub_tree("#{xdg_line}\n") }

          it('lists it') do
            expect(act).to eq(["#{root}/lib/run.rb: #{xdg_line}"])
          end
        end

        context 'when a features file has a full path to open' do
          let(:act) { scanner.hits(root) }
          let(:hit) { "#{root}/features/run.rb: #{open_line}" }

          before { stub_tree("#{open_line}\n", 'features') }

          it('lists it') { expect(act).to eq([hit]) }
        end

        context 'when no file has a full path' do
          let(:act) { scanner.hits(root) }

          before { stub_tree("system('open', url)\n") }

          it('finds none') { expect(act).to eq([]) }
        end

        context 'when a file names a path that only starts like open' do
          let(:act) { scanner.hits(root) }

          before { stub_tree("#{open_line}ed\n") }

          it('finds none') { expect(act).to eq([]) }
        end

        context 'when the scan finds nothing' do
          let(:act) { guard.scan }

          before { mock(scanner).hits(ROOT) { [] } }

          it('passes') { quiet { act } }
        end

        context 'when a zshrc of another home puts a real folder first' do
          let(:act) { guard.check([bin], other_env) }

          before do
            stub_rc(other, zshrc: shape("#{real}:#{bin}"))
            stub_probe(other_env, %w[-ic], in_dir(real))
          end

          let(:msg) do
            "path guard: zsh runs open from #{real}/open, not #{bin}/open\n"
          end

          it('refuses') { kernel_abort(msg) { act } }
        end

        context 'when the first folder changes and the zshrc does not' do
          let(:act) { guard.check([second], second_env) }
          let(:second_env) { env.merge('PATH' => "#{second}:#{sys}:/bin") }

          before do
            stub_rc(home)
            stub_probe(bin_env, %w[-ic], in_dir(bin))
            quiet { guard.check([bin], bin_env) }
            stub_probe(second_env, %w[-ic], in_dir(second))
          end

          it('looks up again') { quiet { act } }
        end

        context 'when the PATH given to zsh changes' do
          let(:act) { guard.check([bin], wrong_env) }

          before do
            stub_rc(home)
            stub_probe(bin_env, %w[-ic], in_dir(bin))
            quiet { guard.check([bin], bin_env) }
            stub_probe(wrong_env, %w[-ic], real_open)
          end

          let(:msg) do
            "path guard: zsh runs open from #{sys}/open, not #{bin}/open\n"
          end

          it('looks up again') { kernel_abort(msg) { act } }
        end

        %w[bin spec].each do |dir|
          context "when a #{dir} file has a full path to open" do
            let(:act) { scanner.hits(root) }
            let(:hit) { "#{root}/#{dir}/run.rb: #{open_line}" }

            before { stub_tree("#{open_line}\n", dir) }

            it('lists it') { expect(act).to eq([hit]) }
          end
        end

        %w[
          /usr/sbin /usr/local/bin /opt/homebrew/bin /x/.local/bin
        ].each do |dir|
          context "when a file has a full path in #{dir}" do
            let(:act) { scanner.hits(root) }
            let(:hit) { "#{root}/lib/run.rb: #{dir}/open" }

            before { stub_tree("#{dir}/open\n") }

            it('lists it') { expect(act).to eq([hit]) }
          end
        end

        %w[claude security].each do |name|
          context "when a file has a full path to #{name}" do
            let(:act) { scanner.hits(root) }
            let(:hit) { "#{root}/lib/run.rb: #{sys}/#{name}" }

            before { stub_tree("#{sys}/#{name}\n") }

            it('lists it') { expect(act).to eq([hit]) }
          end
        end

        describe 'the install of the guard' do
          let(:act) { guard.install }
          let(:claude) { "/fake/#{mark}/claude" }
          let(:new_path) { "#{bin}:#{claude}:#{sys}" }
          let(:script) { FALSE }

          def stub_path
            stub(ENV).fetch('PATH') { sys }
            mock(ENV).[]=('PATH', new_path)
          end

          def stub_dirs
            stub(host).mktmpdir('false_bin') { bin }
            stub(host).mktmpdir('false_claude') { claude }
            stub(host).mktmpdir('guard_home') { home }
          end

          def script_path(name)
            File.join(name == 'claude' ? claude : bin, name)
          end

          def stub_scripts
            names.each do |name|
              stub(host).script(script_path(name), FALSE)
            end
          end

          def stub_scan
            %w[lib bin spec features].each do |dir|
              stub(host).files(File.join(ROOT, dir)) { [] }
            end
          end

          def stub_names(found, zsh)
            stub_which(sys, found)
            stub(host).which('zsh', sys) { zsh }
          end

          def stub_setup(found = bin_found(bin, names), zsh = '')
            stub_path
            stub_dirs
            stub_scripts
            stub_scan
            stub_names(found, zsh)
          end

          def stub_install(found = bin_found(bin, names), zsh = '')
            stub_setup(found, zsh)
            stub(host).at_exit.with_no_args
          end

          context 'when the cleanup runs at the exit' do
            before do
              stub_setup
              stub(host).at_exit.with_no_args { |&block| block.call }
              mock(host).remove(bin)
              mock(host).remove(claude)
              mock(host).remove(home)
            end

            it('cleans up at the exit') { quiet { act } }
          end

          context 'when the scan and the names are clean' do
            before do
              stub_install
              stub(scanner).hits(ROOT) { [] }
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
              mock(scanner).hits(ROOT) { [hit] }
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
              stub(scanner).hits(ROOT) { [] }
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
              stub(scanner).hits(ROOT) { [] }
              stub_rc(home)
              stub_probe(env, %w[-ic], real_open)
            end

            it('refuses') { kernel_abort(msg) { act } }
          end

          context 'when every name gets the refusing script' do
            before do
              stub_install
              stub(scanner).hits(ROOT) { [] }
              names.each { |name| mock(host).script(script_path(name), script) }
            end

            it('writes the refusing script') { quiet { act } }
          end

          context 'when open is written to the false bin' do
            before do
              stub_install
              stub(scanner).hits(ROOT) { [] }
              mock(host).script(script_path('open'), script)
            end

            it('writes open to the false bin') { quiet { act } }
          end
        end

        describe 'the lookup of the names' do
          let(:act) { guard.lookup(['zsh', '-ic'], bin_env) }

          context 'when only the zshenv changes' do
            let(:moved_env) { bin_env.merge('HOME' => other) }
            let(:act) { guard.lookup(['zsh', '-ic'], moved_env) }

            before do
              stub_rc(home)
              stub_probe(bin_env, %w[-ic], in_dir(bin))
              guard.lookup(['zsh', '-ic'], bin_env)
              stub_rc(other, zshenv: "# #{rand}\n")
              stub_probe(moved_env, %w[-ic], in_dir(bin))
            end

            it('looks up again') { expect(act).to eq(bin_found(bin, names)) }
          end

          context 'when another home has the same zshrc' do
            let(:act) { guard.lookup(['zsh', '-ic'], other_env) }

            before do
              stub_rc(home, zshrc: shape(bin))
              stub_probe(bin_env, %w[-ic], in_dir(bin))
              guard.lookup(['zsh', '-ic'], bin_env)
              stub_rc(other, zshrc: shape(bin))
            end

            it('reuses the lookup') { expect(act).to eq(bin_found(bin, names)) }
          end

          context 'when another home has the same zshrc and its names' do
            let(:act) { guard.lookup(['zsh', '-ic'], other_env) }

            before do
              stub_rc(home)
              stub_probe(bin_env, %w[-ic], in_dir(home))
              guard.lookup(['zsh', '-ic'], bin_env)
              stub_rc(other)
            end

            it('reads its own home') do
              expect(act).to eq(bin_found(other, names))
            end
          end

          context 'when the zshrc names the home twice' do
            let(:act) { guard.lookup(['zsh', '-ic'], other_env) }

            before do
              stub_rc(home, zshrc: "# #{home}\n# #{home}\n")
              stub_probe(bin_env, %w[-ic], in_dir(bin))
              guard.lookup(['zsh', '-ic'], bin_env)
              stub_rc(other, zshrc: "# #{other}\n# #{home}\n")
              stub_probe(other_env, %w[-ic], in_dir(second))
            end

            it('reads its own names') do
              expect(act).to eq(bin_found(second, names))
            end
          end

          context 'when only the zshrc changes' do
            let(:act) { guard.lookup(['zsh', '-ic'], other_env) }

            before do
              stub_rc(home)
              stub_probe(bin_env, %w[-ic], in_dir(bin))
              guard.lookup(['zsh', '-ic'], bin_env)
              stub_rc(other, zshrc: "# #{rand}\n")
              stub_probe(other_env, %w[-ic], in_dir(bin))
            end

            it('looks up again') { expect(act).to eq(bin_found(bin, names)) }
          end

          context 'when zsh does not print the last name' do
            before do
              stub_rc(home)
              stub_probe(bin_env, %w[-ic], in_dir(bin).first(3))
            end

            it('reads a missing name as empty') do
              expect(act['xdg-open']).to eq('')
            end
          end

          context 'when zsh finds the names in the home folder' do
            let(:act) { guard.check([home], env) }

            before do
              stub_rc(home)
              stub_probe(env, %w[-ic], in_dir(home))
            end

            it('reads the home folder') { expect(quiet { act }).to eq(names) }
          end
        end

        describe 'the refusing script' do
          let(:refusal) { "#!/bin/sh\necho \"refused: $0 $*\" >&2\nexit 1\n" }
          let(:text) { FALSE }

          it('exits 1 with the refusal') { expect(text).to eq(refusal) }
        end

        describe 'the root of the scan' do
          let(:code) { File.expand_path('../..', __dir__) }

          it('is the code folder') { expect(ROOT).to eq(code) }
        end
      end
    end
  end
end
