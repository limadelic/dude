require_relative '../../../../lib/dude/env'
require_relative '../../../../lib/dude/terminal'
require_relative '../open_check'
require_relative 'host'
require_relative 'lookup'
require_relative 'scan'

module Spec
  module Path
    class Guard
      Env = Dude::Env
      Terminal = Dude::Terminal
      NAMES = %w[open claude security xdg-open]
      FALSE = "#!/bin/sh\necho \"refused: $0 $*\" >&2\nexit 1\n"
      ROOT = File.expand_path('../../../..', __dir__)

      class << self
        attr_reader :dir, :claude_dir

        def install
          prepare
          Env['PATH'] = path_with(dirs, Env.fetch('PATH'))
          scan
          check_shells(dirs, @env)
          Host.at_exit { remove([*dirs, @env['HOME']]) }
        end

        def dirs
          [dir, claude_dir]
        end

        def path_with(dirs, path)
          [*dirs, path].join(':')
        end

        def check_shells(dirs, env)
          path_check(dirs, env)
          return unless zsh?(env)

          check(dirs, env)
          check(dirs, env, %w[-c])
        end

        def zsh?(env)
          !Host.which('zsh', Lookup.search(env)).empty?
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

          Terminal.abort "path guard: full path to a guarded command:\n" \
                "#{hits.join("\n")}"
        end

        def path_check(dirs, env)
          path = Lookup.search(env)
          found = NAMES.to_h { |name| [name, Host.which(name, path)] }
          verify('process', found, dirs)
        end

        def check(dirs, env, flags = %w[-ic])
          verify('zsh', Lookup.find(['zsh', *flags], env, NAMES), dirs)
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
          Terminal.abort "path guard: #{where} runs #{name} from #{shown}, " \
                "not #{want.join(' or ')}"
        end
      end
    end
  end
end
