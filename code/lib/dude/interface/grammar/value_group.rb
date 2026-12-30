require_relative '../../dudes/paint'

module Dude
  module Interface
    module Grammar
      class ValueGroup
        COLOR = Dudes::Paint::COLOR

        PATTERNS = {
          'color' => COLOR,
          'timeout' => /\A(off|[1-9]\d*)\z/
        }

        def initialize(verb, pattern)
          @verb = verb
          @pattern = pattern
        end

        def call(before, after)
          return front(after) if before.empty?
          return unless after.size <= 1 && after.all? { |word| value?(word) }

          [before, @verb, after]
        end

        private

        def front(after)
          return if after.empty? || after.size > 2
          return if after.one? && value?(after.first)
          return if after.size == 2 && !value?(after.last)

          [[after.first], @verb, after.drop(1)]
        end

        def value?(word) = word.match?(@pattern)
      end
    end
  end
end
