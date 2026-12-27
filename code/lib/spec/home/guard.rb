require 'etc'
require 'pty'

module Spec
  class Home
    class Guard
      class << PTY
        alias real_spawn spawn

        def spawn(*args, **opts)
          env = args.first.is_a?(Hash) ? args.first : {}
          home = File.realpath(env.fetch('HOME', ENV.fetch('HOME')))
          real = File.realpath(Etc.getpwuid.dir)
          raise "home guard: child gets the real home #{home}" if home == real

          real_spawn(*args, **opts)
        end
      end
    end
  end
end
