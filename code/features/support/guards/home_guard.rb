require 'etc'
require 'pty'
require_relative '../../../lib/dude/env'
require_relative '../../../lib/dude/files'

module Spec
  class HomeGuard
    Env = Dude::Env
    Files = Dude::Files

    class << PTY
      alias real_spawn spawn

      def spawn(*args, **opts)
        env = args.first.is_a?(Hash) ? args.first : {}
        home = Files.realpath(env.fetch('HOME', Env.fetch('HOME')))
        real = Files.realpath(Etc.getpwuid.dir)
        raise "home guard: child gets the real home #{home}" if home == real

        real_spawn(*args, **opts)
      end
    end
  end
end
