require 'json'
require 'time'

module Dude
  module Local
    class Words
      WINDOW = 60
      REMINDER = %r{<system-reminder>.*?</system-reminder>}m
      COMMAND_NAME = %r{<command-name>(.*?)</command-name>}m
      COMMAND_ARGS = %r{<command-args>(.*?)</command-args>}m

      def initialize(path)
        @path = path
      end

      def call
        return [] unless File.file?(@path)

        ordered.each_with_object([]) do |word, kept|
          kept << word unless repeat?(kept, word)
        end
      end

      private

      def ordered
        entries.sort_by.with_index { |word, i| [Time.parse(word[:time]), i] }
      end

      def entries
        File.foreach(@path).each_with_object([]) do |line, words|
          word = entry(parse(line))
          words << word if word
        end
      end

      def parse(line)
        row = JSON.parse(line)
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
        return unless row.dig('origin', 'kind') == 'human'
        return if row['isMeta'] == true
        return if row['promptSource'] == 'suggestion_accepted'

        word(row, words(text(row.dig('message', 'content'))), 'typed')
      end

      def queued(row)
        return unless row.dig('attachment', 'type') == 'queued_command'
        return unless row.dig('attachment', 'origin', 'kind') == 'human'

        word(row, words(row.dig('attachment', 'prompt').to_s), 'queued')
      end

      def text(content)
        return content if content.is_a?(String)
        return '' unless content.is_a?(Array)

        parts = content.select { |part| part['type'] == 'text' }
        parts.map { |part| part['text'] }.join("\n")
      end

      def words(raw)
        command(raw.gsub(REMINDER, '').strip)
      end

      def command(text)
        return text unless text.include?('<command-name>')

        args = text[COMMAND_ARGS, 1].to_s.strip
        args.empty? ? '' : "#{text[COMMAND_NAME, 1]} #{args}"
      end

      def word(row, text, source)
        return if text.empty? || row['timestamp'].nil?

        { time: row['timestamp'], text: text, source: source }
      end

      def repeat?(kept, word)
        kept.any? do |earlier|
          earlier[:text] == word[:text] && within?(earlier, word)
        end
      end

      def within?(earlier, word)
        Time.parse(word[:time]) - Time.parse(earlier[:time]) <= WINDOW
      end
    end
  end
end
