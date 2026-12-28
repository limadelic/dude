require 'json'
require 'time'
require_relative '../../files'

module Dude
  module Local
    module Recap
      class Words
        WINDOW = 60
        REMINDER = %r{<system-reminder>.*?</system-reminder>}m
        COMMAND_NAME = %r{<command-name>(.*?)</command-name>}m
        COMMAND_ARGS = %r{<command-args>(.*?)</command-args>}m
        TAG = %r{
          <command-(name|message|args)>(?:(?!</command-).)*</command-\1>
        }mx
        ENVELOPE = /\A\s*(?:#{TAG}\s*)+\z/m

        def initialize(path)
          @path = path
        end

        def call
          return [] unless Files.file?(@path)

          pending = Hash.new { |hash, text| hash[text] = [] }
          ordered.each_with_object([]) do |(at, word), kept|
            kept << word unless repeat?(pending[word[:text]], at, word)
          end
        end

        private

        def ordered
          entries.sort_by.with_index do |(at, _), index|
            [at, index]
          end
        end

        def entries
          Files.foreach(@path).each_with_object([]) do |line, words|
            found = entry(parse(line))
            words << found if found
          end
        end

        def parse(line)
          row = JSON.parse(line.dup.force_encoding('UTF-8').scrub)
          row if row.is_a?(Hash)
        rescue JSON::ParserError
          nil
        end

        def entry(row)
          return unless row

          case row['type']
          when 'user' then typed(row)
          when 'attachment' then queued(row)
          end
        end

        def typed(row)
          return unless fields(row['origin'])['kind'] == 'human'
          return if row['isMeta'] == true
          return if row['promptSource'] == 'suggestion_accepted'

          word(row, words(text(fields(row['message'])['content'])), 'typed')
        end

        def queued(row)
          attachment = fields(row['attachment'])
          return unless attachment['type'] == 'queued_command'
          return unless fields(attachment['origin'])['kind'] == 'human'

          word(row, words(text(attachment['prompt'])), 'queued')
        end

        def fields(value)
          value.is_a?(Hash) ? value : {}
        end

        def text(content)
          return content if content.is_a?(String)
          return '' unless content.is_a?(Array)

          parts = content.select { |part| text_part?(fields(part)) }
          parts.map { |part| part['text'] }.join("\n")
        end

        def text_part?(part)
          part['type'] == 'text' && part['text'].is_a?(String)
        end

        def words(raw)
          command(raw.gsub(REMINDER, '').strip)
        end

        def command(text)
          name = text[COMMAND_NAME, 1]
          return text unless name && text.match?(ENVELOPE)

          args = text[COMMAND_ARGS, 1].to_s.strip
          args.empty? ? '' : "#{name} #{args}"
        end

        def word(row, body, source)
          at = moment(row['timestamp'])
          return if body.empty? || at.nil?

          [at, { time: row['timestamp'], text: body, source: source }]
        end

        def moment(value)
          Time.parse(value) if value.is_a?(String)
        rescue ArgumentError, RangeError
          nil
        end

        def repeat?(unpaired, at, word)
          unpaired.shift while unpaired.any? && at - unpaired.first[0] > WINDOW
          twin = unpaired.index { |earlier| twins?(earlier, at, word) }
          twin ? unpaired.delete_at(twin) : unpaired << [at, word]
          !twin.nil?
        end

        def twins?(earlier, at, word)
          earlier[1][:source] != word[:source] && at - earlier[0] <= WINDOW
        end
      end
    end
  end
end
