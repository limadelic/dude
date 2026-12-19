module Dude
  module Silo
    class Keep
      def initialize(predicates)
        @predicates = predicates
      end

      def call(name, owner)
        @predicates.all? { |predicate| predicate.call(name, owner) }
      end

      def with(predicate)
        Keep.new([*@predicates, predicate])
      end
    end
  end
end
