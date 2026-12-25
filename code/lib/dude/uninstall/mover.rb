require 'fileutils'

module Dude
  class Uninstall
    module Mover
      def self.move(from, to)
        FileUtils.mkdir_p(File.dirname(to))
        FileUtils.mv(from, to)
        true
      rescue SystemCallError
        false
      end
    end
  end
end
