require 'cronex'

module Dude
  module Dudes
    module Talk
      module Loops
        class Period
          include Cronex
          Descriptor = ExpressionDescriptor

          def initialize(cron)
            @cron = cron
          end

          def to_s
            return words unless window?

            words.sub(/,[^,]*past the hour/, '')
          end

          private

          def words
            Descriptor.new(@cron).description
          end

          def window?
            start, step = @cron.match(%r{\A(\d+)-59/(\d+) })&.captures
            start.to_i < step.to_i
          end
        end
      end
    end
  end
end
