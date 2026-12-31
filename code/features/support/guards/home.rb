require_relative '../../../lib/dude/env'
require_relative '../../../lib/dude/files'
require_relative '../../../lib/dude/shell'

module Spec
  class Home
    Env = Dude::Env
    Files = Dude::Files
    Shell = Dude::Shell
    include RbConfig
    SEPARATOR = CONFIG['PATH_SEPARATOR']

    class << self
      attr_reader :dir

      def install(env = Env)
        @dir = Files.mktmpdir('spec_home')
        set(env, dir)
        Shell.at_exit { Files.rm_rf(dir) }
      end

      def set(env, folder)
        gems(env)
        env['HOME'] = env['TMPDIR'] = folder
        env['POMO_STATUS_FILE'] = "#{folder}/pomo.status"
      end

      def gems(env)
        env['GEM_HOME'] = Gem.dir
        env['GEM_PATH'] = Gem.path.join(SEPARATOR)
        env.delete('ZDOTDIR')
      end

      def shell(zdotdir, env)
        env['ZDOTDIR'] = zdotdir
        env.delete('GIT_INDEX_FILE')
      end
    end
  end
end
