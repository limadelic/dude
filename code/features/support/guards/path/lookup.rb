require_relative '../../../../lib/dude/env'
require_relative 'host'
require_relative 'marks'

module Spec
  module Path
    class Lookup
      Env = Dude::Env
      PROBE = 'for n in "$@"; do printf "%s\n" "$(command -v "$n")"; done'

      def self.find(shell, env, names)
        marks = Marks.new(env['HOME'])
        @found ||= {}
        found = key(shell, env, marks)
        stored = @found[found] ||= names_found(shell, env, names, marks)
        stored.transform_values { |path| marks.unmark(path) }
      end

      def self.key(shell, env, marks)
        [shell, marks.mark(rc_text(env['HOME'])), marks.mark(search(env))]
      end

      def self.search(env)
        env.fetch('PATH', Env.fetch('PATH'))
      end

      def self.rc_text(home)
        files = %w[.zshenv .zshrc]
        files.map { |file| Host.read(File.join(home, file)) }.join
      end

      def self.names_found(shell, env, names, marks)
        out = Host.shell(env, *shell, PROBE, 'guard', *names)
        paths = out.lines(chomp: true)
        names.zip(paths).to_h { |name, path| [name, marks.mark(path.to_s)] }
      end
    end
  end
end
