module Dude
  module Interface
    module Target
      class Options
        def initialize(selector, sets)
          @selector = selector
          @sets = sets
        end

        def call
          extra = {}
          extra[:sets] = @sets.call(@selector) if filtering?
          extra[:minus] = @sets.minus(@selector) if @selector.minus.any?
          @selector.options.merge(extra)
        end

        private

        def filtering?
          @selector.filters.any? || @selector.dons.any?
        end
      end
    end
  end
end
