require 'open3'

module Dude
  module Disk
    class Free
      GB = 1024.0**2

      def initialize(home = Dir.home)
        @home = home
      end

      def size = (blocks / GB).round

      private

      def blocks
        out, = Open3.capture2('df', '-Pk', @home)
        out.lines.last.split[3].to_i
      end
    end
  end
end
