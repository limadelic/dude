require_relative '../format'

module Dude
  module Interface
    class Bar
      module Line
        module Tokens
          class Percentage
            include Format

            WINDOW = 'CLAUDE_CODE_AUTO_COMPACT_WINDOW'
            DEFAULT_WINDOW = 200_000

            def initialize(session, window)
              @session = session
              @window = window.to_i
            end

            def value
              tokens = total_tokens
              pct = measure(tokens)
              clamp(pct)
            end

            def of(tokens)
              clamp(
                compact? ? window_share(tokens) : share(tokens)
              )
            end

            def measure(tokens)
              return fallback unless compact?

              tokens > 0 ? window_share(tokens) : fallback
            end

            def window_share(tokens)
              threshold = compact_size - 33_000
              tokens * 100 / threshold.to_f
            end

            private

            def compact? = @window > 0

            def share(tokens)
              (tokens * 100 / session_size.to_f).round
            end

            def session_size
              size = @session.dig('context_window', 'context_window_size').to_i
              size > 0 ? size : DEFAULT_WINDOW
            end

            def compact_size
              cw = @session['context_window'] || {}
              session_window = cw['context_window_size'].to_i

              candidates = [@window, session_window, DEFAULT_WINDOW]
                .select { |w| w > 0 }
              candidates.min
            end

            def total_tokens
              cw = @session['context_window'] || {}
              cw['total_input_tokens'].to_i
            end

            def fallback
              @session.dig('context_window', 'used_percentage')
            end
          end
        end
      end
    end
  end
end
