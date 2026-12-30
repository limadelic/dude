require_relative 'log'

module Dude
  module Interface
    class Bar
      module Line
        module Tokens
          class Base
            attr_reader :state

            def initialize(session, percentage, state = {})
              @percentage = percentage
              @log = Log.new(session['transcript_path'])
              @state = state.is_a?(Hash) ? state : {}
            end

            def tick
              mark, floor = @state.values_at('mark', 'floor')
              @state = @log.advance(@state)
              @state = @state.merge(
                'floor' => (floor if @state['mark'] == mark)
              )
              @state = @state.merge('floor' => lowest) unless @state['tokens']
              peek
            end

            def peek
              tokens = @state['tokens']
              return @percentage.of(tokens) if tokens

              @state['floor'] || @percentage.value
            end

            private

            def lowest = [@state['floor'], @percentage.value].compact.min
          end
        end
      end
    end
  end
end
