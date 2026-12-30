require_relative '../../env'
require_relative '../../shell'

module Dude
  module Usage
    module Disk
      class Free
        GB = 1024.0**2

        def size = (blocks / GB).round

        private

        def blocks
          out, = Shell.capture2('df', '-Pk', Env.home)
          out.lines.last.split[3].to_i
        end
      end
    end
  end
end
