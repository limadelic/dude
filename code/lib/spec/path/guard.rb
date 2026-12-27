require_relative '../open_check'
require_relative 'host'
require_relative 'marks'
require_relative 'scan'

module Spec
  module Path
    class Guard
      NAMES = %w[open claude security xdg-open]
      FALSE = "#!/bin/sh\necho \"refused: $0 $*\" >&2\nexit 1\n"
      PROBE = 'for n in "$@"; do printf "%s\n" "$(command -v "$n")"; done'
      ROOT = File.expand_path('../../..', __dir__)

      class << self
        attr_reader :dir, :claude_dir, :env, :found

        def install
          prepare
          ENV['PATH'] = path_with(dirs, ENV.fetch('PATH'))
          scan
          check_shells(dirs, env)
          Host.at_exit { remove([*dirs, env['HOME']]) }
        end

        def dirs
          [dir, claude_dir]
        end

        def path_with(dirs, path)
          [*dirs, path].join(':')
        end

        def check_shells(dirs, env)
          process_check(dirs, env)
          return unless zsh?(env)

          check(dirs, env)
          check(dirs, env, %w[-c])
        end

        def zsh?(env)
          !Host.which('zsh', search(env)).empty?
        end

        def search(env)
          env.fetch('PATH', ENV.fetch('PATH'))
        end

        def prepare
          @dir = Host.mktmpdir('false_bin')
          @claude_dir = Host.mktmpdir('false_claude')
          NAMES.each { |name| write(name) }
          home = Host.mktmpdir('guard_home')
          @env = { 'HOME' => home, 'ZDOTDIR' => home }
        end

        def remove(paths)
          paths.each { |path| Host.remove(path) }
        end

        def write(name)
          path = File.join(name == 'claude' ? claude_dir : dir, name)
          Host.script(path, FALSE)
        end

        def scan
          hits = Scan.hits(ROOT)
          return if hits.empty?

          abort "path guard: full path to a guarded command:\n" \
                "#{hits.join("\n")}"
        end

        def process_check(dirs, env = {})
          path = search(env)
          found = NAMES.to_h { |name| [name, Host.which(name, path)] }
          verify('process', found, dirs)
        end

        def check(dirs, env = {}, flags = %w[-ic], bin = nil)
          verify('zsh', lookup(['zsh', *flags], env, bin), dirs)
        end

        def shell_check(dirs, bin, home)
          check(dirs, zsh_env(home), %w[-lic], bin)
        end

        def zsh_env(home)
          { 'HOME' => home, 'ZDOTDIR' => nil }
        end

        def lookup(shell, env, bin)
          marks = Marks.new(env['HOME'], bin)
          @found ||= {}
          found = key(shell, env, marks)
          stored = @found[found] ||= names_found(shell, env, marks)
          stored.transform_values { |found| marks.unmark(found) }
        end

        def key(shell, env, marks)
          [shell, marks.mark(rc_text(env['HOME'])), marks.mark(search(env))]
        end

        def rc_text(home)
          files = %w[.zshenv .zshrc]
          files.map { |file| Host.read(File.join(home, file)) }.join
        end

        def names_found(shell, env, marks)
          out = Host.shell(env, *shell, PROBE, 'guard', *NAMES)
          paths = out.lines(chomp: true)
          NAMES.zip(paths).to_h { |name, path| [name, marks.mark(path.to_s)] }
        end

        def verify(where, found, dirs)
          NAMES.each do |name|
            want = wanted(name, dirs)
            next if want.include?(found[name])

            fail_on(where, name, found[name], want)
          end
        end

        def wanted(name, dirs)
          dirs.map { |dir| File.join(dir, name) }
        end

        def fail_on(where, name, found, want)
          shown = found.empty? ? 'nothing' : found
          abort "path guard: #{where} runs #{name} from #{shown}, " \
                "not #{want.join(' or ')}"
        end
      end
    end
  end
end
