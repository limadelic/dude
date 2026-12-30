require 'json'
require_relative '../../../../files'
require_relative '../../../../usage/log/whole_lines'

module Dude
  module Interface
    class Bar
      module Line
        module Tokens
          class Log
            include Usage::Log::WholeLines

            COMPACT = '"subtype":"compact_boundary"'
            USAGE = '"usage"'
            CHUNK = 1 << 20
            TOKEN_KEYS = %w[
              input_tokens cache_read_input_tokens cache_creation_input_tokens
            ].freeze

            def initialize(path)
              @path = path
            end

            def advance(state)
              return state unless @path && Files.file?(@path)

              size = Files.size(@path)
              return fresh(size) unless valid?(state, size)

              consume(state, size)
            end

            private

            def valid?(state, size)
              state['path'] == @path && count?(state['offset']) &&
                state['offset'].between?(0, size) &&
                count?(state['tokens']) && count?(state['mark'])
            end

            def count?(value) = value.nil? || value.is_a?(Integer)

            def fresh(size)
              mark = compact_at(size)
              {
                'path' => @path,
                'offset' => lines_end(size),
                'tokens' => first_usage(mark || 0, size),
                'mark' => mark
              }
            end

            def consume(state, size)
              cur = state.slice('offset', 'tokens', 'mark').merge(
                'path' => @path
              )
              whole_lines(@path, cur['offset'], size) do |line|
                cur = step(cur, line)
              end
              cur
            end

            def step(cur, line)
              base = line.include?(COMPACT) ? reset(cur) : cur
              base.merge(
                'tokens' => base['tokens'] || usage_of(line),
                'offset' => base['offset'] + line.bytesize
              )
            end

            def reset(cur) = cur.merge('tokens' => nil, 'mark' => cur['offset'])

            def first_usage(from, size)
              whole_lines(@path, from, size) do |line|
                tokens = usage_of(line)
                return tokens if tokens
              end
              nil
            end

            def compact_at(size)
              mark = rfind(COMPACT, size)
              mark && (rfind("\n", mark) || -1) + 1
            end

            def lines_end(size)
              newline = rfind("\n", size)
              newline ? newline + 1 : 0
            end

            def rfind(needle, pos)
              low = [pos - CHUNK, 0].max
              idx = read(low, pos - low).rindex(needle.b)
              return low + idx if idx

              low.zero? ? nil : rfind(needle, low + needle.bytesize - 1)
            end

            def read(from, length)
              Files.open(@path, 'rb') do |f|
                f.seek(from)
                f.read(length)
              end
            end

            def usage_of(line)
              parsed = parse(line)
              return unless parsed.is_a?(Hash) && parsed['isSidechain'] != true

              tokens_of(parsed['message'])
            end

            def tokens_of(message)
              usage = message.is_a?(Hash) ? message['usage'] : nil
              return unless usage.is_a?(Hash)

              total = TOKEN_KEYS.sum { usage[_1].to_i }
              total.positive? ? total : nil
            end

            def parse(line)
              return unless line.include?(USAGE)

              Files.data(line)
            end
          end
        end
      end
    end
  end
end
