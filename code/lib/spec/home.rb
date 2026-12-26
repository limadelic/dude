require 'fileutils'
require 'tmpdir'

module Spec
  class Home
    class << self
      attr_reader :dir

      def install
        ENV['GEM_HOME'] = Gem.dir
        ENV['GEM_PATH'] = Gem.path.join(File::PATH_SEPARATOR)
        @dir = Dir.mktmpdir('spec_home')
        ENV['HOME'] = ENV['TMPDIR'] = dir
        at_exit { FileUtils.rm_rf(dir) }
      end
    end
  end
end
