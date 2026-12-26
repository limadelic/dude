require 'open3'
require 'tmpdir'
require_relative 'path_marks'
require_relative 'path_scan'

module Spec
  class PathGuard
    NAMES = %w[open claude azor security xdg-open]
    FALSE = "#!/bin/sh\necho \"refused: $0 $*\" >&2\nexit 1\n"
    PROBE = 'for n in "$@"; do printf "%s\n" "$(command -v "$n")"; done'
    ROOT = File.expand_path('../..', __dir__)

    class << self
      attr_reader :dir, :claude_dir, :env, :found

      def install
        prepare
        ENV['PATH'] = "#{dir}:#{claude_dir}:#{ENV.fetch('PATH')}"
        scan
        check_shells
        dir
      end

      def check_shells
        process_check([dir, claude_dir], env)
        check([dir, claude_dir], env)
        check([dir, claude_dir], env, %w[-c])
      end

      def prepare
        @dir = Dir.mktmpdir('false_bin')
        @claude_dir = Dir.mktmpdir('false_claude')
        NAMES.each { |name| write(name) }
        home = Dir.mktmpdir('guard_home')
        @env = { 'HOME' => home, 'ZDOTDIR' => home }
      end

      def write(name)
        path = File.join(name == 'claude' ? claude_dir : dir, name)
        File.write(path, FALSE)
        File.chmod(0o755, path)
      end

      def scan
        hits = PathScan.hits(ROOT)
        return if hits.empty?

        abort "path guard: full path to a guarded command:\n#{hits.join("\n")}"
      end

      def process_check(dirs, env = {})
        path = env.fetch('PATH', ENV.fetch('PATH'))
        found = NAMES.to_h { |name| [name, resolve(name, path)] }
        verify('process', found, dirs)
      end

      def resolve(name, path)
        hits = path.split(':').map { |dir| File.join(dir, name) }
        hits.find { |file| File.executable?(file) }.to_s
      end

      def check(dirs, env = {}, flags = %w[-ic], gone = [], bin = nil)
        verify('zsh', lookup(['zsh', *flags], env, bin), dirs, gone)
      end

      def shell_check(bin, home)
        check([dir, claude_dir, bin], zsh_env(home), %w[-lic], [], bin)
      end

      def shell_check_without_claude(home, bin = nil)
        check([dir, *bin], zsh_env(home), %w[-lic], %w[claude], bin)
      end

      def zsh_env(home)
        { 'HOME' => home, 'ZDOTDIR' => nil }
      end

      def drop_claude(folders)
        folders.reject { |folder| File.exist?(File.join(folder, 'claude')) }
      end

      def lookup(shell, env, bin)
        marks = PathMarks.new(env['HOME'], bin)
        @found ||= {}
        found = key(shell, env, marks)
        stored = @found[found] ||= names_found(shell, env, marks)
        stored.transform_values { |found| marks.unmark(found) }
      end

      def key(shell, env, marks)
        path = env.fetch('PATH', ENV.fetch('PATH'))
        [shell, marks.mark(rc_text(env['HOME'])), marks.mark(path)]
      end

      def rc_text(home)
        %w[.zshenv .zshrc].map { |file| read(File.join(home, file)) }.join
      end

      def read(path)
        File.exist?(path) ? File.read(path) : ''
      end

      def names_found(shell, env, marks)
        out, = Open3.capture3(env, *shell, PROBE, 'guard', *NAMES)
        paths = out.lines(chomp: true)
        NAMES.zip(paths).to_h { |name, path| [name, marks.mark(path.to_s)] }
      end

      def verify(where, found, dirs, gone = [])
        NAMES.each do |name|
          want = wanted(name, dirs, gone)
          next if want.include?(found[name])

          fail_on(where, name, found[name], want)
        end
      end

      def wanted(name, dirs, gone)
        return [''] if gone.include?(name)

        dirs.map { |dir| File.join(dir, name) }
      end

      def fail_on(where, name, found, want)
        shown = found.empty? ? 'nothing' : found
        goal = want.map { |path| path.empty? ? 'nothing' : path }
        abort "path guard: #{where} runs #{name} from #{shown}, " \
              "not #{goal.join(' or ')}"
      end
    end
  end
end
