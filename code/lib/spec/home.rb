require 'fileutils'
require 'tmpdir'

module Spec
  class Home
    class << self
      attr_reader :dir

      def install
        gems
        @dir = Dir.mktmpdir('spec_home')
        ENV['HOME'] = ENV['TMPDIR'] = dir
        ENV['POMO_STATUS_FILE'] = File.join(dir, 'pomo.status')
        at_exit { FileUtils.rm_rf(dir) }
      end

      def gems
        ENV['GEM_HOME'] = Gem.dir
        ENV['GEM_PATH'] = Gem.path.join(File::PATH_SEPARATOR)
        ENV.delete('ZDOTDIR')
      end
    end
  end
end
