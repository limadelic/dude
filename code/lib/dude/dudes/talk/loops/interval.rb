module Dude
  module Dudes
    module Talk
      module Loops
        class Interval
          UNITS = %w[
            m min mins minute minutes minutos h hr hrs hour hours hora horas
            s sec secs second seconds segundos d day days dias
          ].freeze
          UNIT = UNITS.join('|')
          TIMED = /\A\d+\s*(?:#{UNIT})?\z/i
          EVERY = /\A(?:every|each|cada)\s+(?:\d+\s*)?(?:#{UNIT})\z/i

          def self.rest?(text)
            text.empty? || TIMED.match?(text) || EVERY.match?(text)
          end
        end
      end
    end
  end
end
