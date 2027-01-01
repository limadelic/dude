module Dude
  module Dudes
    module Talk
      module Loops
        class Saying
          MESSAGE = %r{<command-message>.*?</command-message>\s*}m
          COMMAND = %r{\A\s*(?:#{MESSAGE})?<command-name>(.*?)</command-name>}m
          ARGS = %r{<command-args>(.*?)</command-args>}m
          LOOP = '/loop'.freeze

          def self.command(text)
            found = COMMAND.match(text)
            found[1] if found
          end

          def self.args(text) = text[ARGS, 1].to_s.strip

          def initialize(row)
            @row = row
          end

          def attachment? = @row['type'] == 'attachment'

          def peer? = kind == 'peer'

          def human? = kind == 'human'

          def counted?
            @row['type'] == 'user' && !@row['isMeta'] &&
              !@row['isSidechain'] && !@row['isCompactSummary'] &&
              @row['promptSource'] != 'system'
          end

          def words = text(content)

          def body
            return words if human?
            return content if @row['origin'].nil? && command?(content)
          end

          def queued
            att = @row['attachment']
            return unless att.is_a?(Hash) && att['type'] == 'queued_command'

            Saying.new(att)
          end

          def prompt = text(@row['prompt'])

          private

          def kind
            origin = @row['origin']
            origin['kind'] if origin.is_a?(Hash)
          end

          def command?(content)
            content.is_a?(String) && COMMAND.match?(content)
          end

          def content
            message = @row['message']
            message['content'] if message.is_a?(Hash)
          end

          def text(content)
            return content if content.is_a?(String)
            return '' unless content.is_a?(Array)

            parts = content.select { |part| text_part?(part) }
            parts.map { _1['text'] }.join("\n")
          end

          def text_part?(part)
            return false unless part.is_a?(Hash)

            part['type'] == 'text' && part['text'].is_a?(String)
          end
        end
      end
    end
  end
end
