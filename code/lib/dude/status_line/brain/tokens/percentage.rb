require_relative '../../format'

module Dude
  module StatusLine
    module Brain
      module Tokens
        class Percentage
          include Dude::StatusLine::Format

          WINDOW = 'CLAUDE_CODE_AUTO_COMPACT_WINDOW'
          DEFAULT_WINDOW = 200_000

          def initialize(session, window = ENV[WINDOW])
            @session = session
            @window = window.to_i
          end

          def value
            tokens = total_tokens
            pct = calculate_percentage(tokens)
            clamp(pct)
          end

          def of(tokens)
            clamp(
              compact_window? ? percentage_from_tokens(tokens) : share(tokens)
            )
          end

          def calculate_percentage(tokens)
            return fallback_percentage unless compact_window?

            tokens > 0 ? percentage_from_tokens(tokens) : fallback_percentage
          end

          def percentage_from_tokens(tokens)
            threshold = autocompact_window - 33_000
            tokens * 100 / threshold.to_f
          end

          private

          def compact_window? = @window > 0

          def share(tokens)
            (tokens * 100 / session_window_size.to_f).round
          end

          def session_window_size
            size = @session.dig('context_window', 'context_window_size').to_i
            size > 0 ? size : DEFAULT_WINDOW
          end

          def autocompact_window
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

          def fallback_percentage
            (@session.dig('context_window', 'used_percentage') || 0)
          end
        end
      end
    end
  end
end
