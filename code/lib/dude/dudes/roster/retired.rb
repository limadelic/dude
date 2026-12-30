module Dude
  module Dudes
    class Roster
      class Retired < Reader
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
