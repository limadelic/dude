module Dude
  module Transcript
    class DudeRegistry
      class Retired < DudeRegistry
        def known_rows
          @all || {}
        end

        def doms
          @all_doms
        end

        private

        def gone?(row, _dom)
          row['removed']
        end

        def views(dudes)
          kept, gone = super
          [gone, kept]
        end
      end
    end
  end
end
