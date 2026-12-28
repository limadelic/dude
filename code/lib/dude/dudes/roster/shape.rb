module Dude
  module Dudes
    def self.shape(...) = Roster.shape(...)

    class Roster
      def self.shape(...) = Shape.new(...)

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
