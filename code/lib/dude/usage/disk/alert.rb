module Dude
  module Usage
    module Disk
      class Alert < Data.define(:kind, :path, :size, :growth, :why)
        def key = "#{kind}|#{path}"

        def line(time, owner)
          format(
            "%s  %s  %.3f GB  %+.3f GB  %s  %s\n",
            time.strftime('%F %R'), path, size, growth, why, owner
          )
        end
      end
    end
  end
end
