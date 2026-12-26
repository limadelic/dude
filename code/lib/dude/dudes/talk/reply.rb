require 'json'

module Dude
  module Dudes
    module Talk
      class Reply
        def initialize(out, name, text)
          @lines = out.lines.reject { |line| line.strip.empty? }
            .map { |line| JSON.parse(line) }
          @name = name
          @text = text
        end

        def sent?
          calls = blocks('tool_use')
          return false unless calls.size == 1

          call = calls.first
          call['name'] == 'SendMessage' && right?(call['input']) &&
            succeeded?(call['id'])
        end

        def right?(input)
          input['to'] == @name && input['message'] == @text
        end

        def succeeded?(id)
          blocks('tool_result').any? do |block|
            block['tool_use_id'] == id && ok?(block)
          end
        end

        def ok?(block)
          !block['is_error'] && texts(block).any? { |text| success?(text) }
        end

        def success?(text)
          parsed = parse(text)
          parsed.is_a?(Hash) && parsed['success'] == true
        end

        def parse(text)
          JSON.parse(text)
        rescue JSON::ParserError
          nil
        end

        def texts(block)
          parts = block['content']
          return [parts] if parts.is_a?(String)

          Array(parts).map { |part| part['text'].to_s }
        end

        def blocks(type)
          @lines.flat_map { |line| content(line) }
            .select { |block| block['type'] == type }
        end

        def content(line)
          message = line['message']
          return [] unless message.is_a?(Hash)

          Array(message['content'])
        end
      end
    end
  end
end
