require 'json'
require 'time'

module Dude
  module Local
    class Words
      WINDOW = 60
      REMINDER = %r{<system-reminder>.*?</system-reminder>}m
      COMMAND_NAME = %r{<command-name>(.*?)</command-name>}m
      COMMAND_ARGS = %r{<command-args>(.*?)</command-args>}m
      TAG = %r{<command-(name|message|args)>(?:(?!</command-).)*</command-\1>}m
      ENVELOPE = /\A\s*(?:#{TAG}\s*)+\z/m

      def initialize(path)
        @path = path
      end

      def call
        return [] unless File.file?(@path)

        unpaired = []
        ordered.each_with_object([]) do |word, kept|
          kept << word unless repeat?(unpaired, word)
        end
      end

      private

      def ordered
        entries.sort_by.with_index do |word, index|
          [Time.parse(word[:time]), index]
        end
      end

      def entries
        File.foreach(@path).each_with_object([]) do |line, words|
          word = entry(parse(line))
          words << word if word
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

      def word(row, text, source)
        return if text.empty? || moment(row['timestamp']).nil?

        { time: row['timestamp'], text: text, source: source }
      end

      def moment(value)
        Time.parse(value) if value.is_a?(String)
      rescue ArgumentError, RangeError
        nil
      end

      def repeat?(unpaired, word)
        twin = unpaired.index { |earlier| twins?(earlier, word) }
        twin ? unpaired.delete_at(twin) : unpaired << word
        !twin.nil?
      end

      def twins?(earlier, word)
        same?(earlier, word) && within?(earlier, word)
      end

      def same?(earlier, word)
        earlier[:text] == word[:text] && earlier[:source] != word[:source]
      end

      def within?(earlier, word)
        Time.parse(word[:time]) - Time.parse(earlier[:time]) <= WINDOW
      end
    end
  end
end
