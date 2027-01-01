module Spec
  module Path
    describe Lookup do
      let(:names) { %w[open claude security xdg-open] }
      let(:mark) { rand.to_s }
      let(:home) { "/fake/#{mark}/home" }
      let(:bin) { "/fake/#{mark}/bin" }
      let(:other) { "/fake/#{mark}/other" }
      let(:sys) { '/usr/bin' }
      let(:env) { { 'HOME' => home, 'ZDOTDIR' => home } }
      let(:other_env) { bin_env.merge('HOME' => other) }
      let(:bin_env) { env.merge('PATH' => "#{bin}:#{sys}:/bin") }
      let(:wrong_env) { env.merge('PATH' => "#{other}:#{sys}:/bin") }
      let(:open_line) { File.join(sys, 'open') }
      let(:real_open) { [open_line, *in_dir(bin).drop(1)] }
      let(:probe_text) do
        'for n in "$@"; do printf "%s\n" "$(command -v "$n")"; done'
      end
      let(:act) { described_class.find(['zsh', '-ic'], bin_env, names) }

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
        stub(Host).read("#{dir}/.zshenv") { zshenv }
        stub(Host).read("#{dir}/.zshrc") { zshrc }
      end

      def stub_probe(shell_env, flags, paths)
        args = [shell_env, 'zsh', *flags, probe_text, 'guard', *names]
        mock(Host).shell(*args) { probe(paths) }
      end

      context 'when only the zshenv changes' do
        let(:moved_env) { bin_env.merge('HOME' => other) }
        let(:act) { described_class.find(['zsh', '-ic'], moved_env, names) }

        before do
          stub_rc(home)
          stub_probe(bin_env, %w[-ic], in_dir(bin))
          described_class.find(['zsh', '-ic'], bin_env, names)
          stub_rc(other, zshenv: "# #{rand}\n")
          stub_probe(moved_env, %w[-ic], in_dir(bin))
        end

        it('looks up again') { expect(act).to eq(bin_found(bin, names)) }
      end

      context 'when another home has the same zshrc' do
        let(:act) { described_class.find(['zsh', '-ic'], other_env, names) }

        before do
          stub_rc(home, zshrc: shape(bin))
          stub_probe(bin_env, %w[-ic], in_dir(bin))
          described_class.find(['zsh', '-ic'], bin_env, names)
          stub_rc(other, zshrc: shape(bin))
        end

        it('reuses the lookup') { expect(act).to eq(bin_found(bin, names)) }
      end

      context 'when another home has the same zshrc and its names' do
        let(:act) { described_class.find(['zsh', '-ic'], other_env, names) }

        before do
          stub_rc(home)
          stub_probe(bin_env, %w[-ic], in_dir(home))
          described_class.find(['zsh', '-ic'], bin_env, names)
          stub_rc(other)
        end

        it('reads its own home') do
          expect(act).to eq(bin_found(other, names))
        end
      end

      context 'when only the zshrc changes' do
        let(:act) { described_class.find(['zsh', '-ic'], other_env, names) }

        before do
          stub_rc(home)
          stub_probe(bin_env, %w[-ic], in_dir(bin))
          described_class.find(['zsh', '-ic'], bin_env, names)
          stub_rc(other, zshrc: "# #{rand}\n")
          stub_probe(other_env, %w[-ic], in_dir(bin))
        end

        it('looks up again') { expect(act).to eq(bin_found(bin, names)) }
      end

      context 'when the PATH changes' do
        let(:act) { described_class.find(['zsh', '-ic'], wrong_env, names) }

        before do
          stub_rc(home)
          stub_probe(bin_env, %w[-ic], in_dir(bin))
          described_class.find(['zsh', '-ic'], bin_env, names)
          stub_probe(wrong_env, %w[-ic], real_open)
        end

        it('looks up again') do
          expect(act).to eq(names.zip(real_open).to_h)
        end
      end

      context 'when zsh prints each path with a newline' do
        before do
          stub_rc(home)
          stub_probe(bin_env, %w[-ic], in_dir(bin))
        end

        it('reads each path without newline') do
          expect(act).to eq(bin_found(bin, names))
        end
      end

      context 'when the zshrc names the home twice' do
        let(:second) { "/fake/#{mark}/second" }
        let(:act) { described_class.find(['zsh', '-ic'], other_env, names) }

        before do
          stub_rc(home, zshrc: "# #{home}\n# #{home}\n")
          stub_probe(bin_env, %w[-ic], in_dir(bin))
          described_class.find(['zsh', '-ic'], bin_env, names)
          stub_rc(other, zshrc: "# #{other}\n# #{home}\n")
          stub_probe(other_env, %w[-ic], in_dir(second))
        end

        it('reads its own names') do
          expect(act).to eq(bin_found(second, names))
        end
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
        let(:act) { described_class.find(['zsh', '-ic'], env, names) }

        before do
          stub_rc(home)
          stub_probe(env, %w[-ic], in_dir(home))
        end

        it('reads the home folder') do
          expect(act).to eq(bin_found(home, names))
        end
      end
    end
  end
end
