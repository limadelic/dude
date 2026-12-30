require 'fileutils'
require 'tmpdir'

module Spec
  class Home
    include RbConfig
    SEPARATOR = CONFIG['PATH_SEPARATOR']

    class << self
      attr_reader :dir

      def install(env = ENV)
        @dir = Dir.mktmpdir('spec_home')
        set(env, dir)
        at_exit { FileUtils.rm_rf(dir) }
      end

      def set(env, folder)
        gems(env)
        env['HOME'] = env['TMPDIR'] = folder
        env['POMO_STATUS_FILE'] = File.join(folder, 'pomo.status')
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
