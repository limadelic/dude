require 'json'

module Dude
  module Dudes
    class Reply
      def initialize(out, name, text)
        @lines = out.lines.map { |line| JSON.parse(line) }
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
        text = Array(block['content']).first.to_h['text']
        JSON.parse(text.to_s)['success'] == true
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
