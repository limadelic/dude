module Dude
  module Dudes
    class Roster
      class Shape
        def initialize(data)
          @data = data
        end

        def call
          return @data unless @data.is_a?(Hash)

          @data.transform_keys { _1 == 'silos' ? 'dudes' : _1 }
        end
      end
    end
  end
end
