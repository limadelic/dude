require_relative '../env'
require_relative '../shell'

module Dude
  module Disk
    class Free
      include Shell

      GB = 1024.0**2

      def initialize(home = Env.home)
        @home = home
      end

      def size = (blocks / GB).round

      private

      def blocks
        out, = capture2('df', '-Pk', @home)
        out.lines.last.split[3].to_i
      end
    end
  end
end
