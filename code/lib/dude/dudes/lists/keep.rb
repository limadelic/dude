module Dude
  module Dudes
    module Lists
      class Keep
        def initialize(predicates, excluded = [])
          @predicates = predicates
          @excluded = excluded
        end

        def call(name, owner)
          @predicates.all? { |predicate| predicate.call(name, owner) } &&
            @excluded.none? { |predicate| predicate.call(name, owner) }
        end

        def with(predicate)
          Keep.new([*@predicates, predicate], @excluded)
        end

        def without(predicate)
          Keep.new(@predicates, [*@excluded, predicate])
        end
      end
    end
  end
end
