require_relative '../hush'

module Dude
  module Dudes
    module Birth
      module Forks
        class Undo
          Hush = Birth::Hush

          def initialize(*items)
            @items = items
          end

          def call
            yield
            nil
          rescue StandardError, SignalException => e
            undo
            e
          end

          private

          def undo
            Hush.quiet
            Hush.each(@items, &:drop)
          end
        end
      end
    end
  end
end
