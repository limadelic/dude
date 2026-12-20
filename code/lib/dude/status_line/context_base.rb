require 'json'
require_relative 'context_percentage'
require_relative 'context_base_cache'

module Dude
  module StatusLine
    class ContextBase
      CLEAR = '<command-name>/clear</command-name>'
      ASSISTANT = '"assistant"'
      TOKEN_KEYS = %w[
        input_tokens cache_read_input_tokens cache_creation_input_tokens
      ]

      def initialize(session)
        @session = session
      end

      def percentage
        ContextPercentage.new(@session).percentage_from_tokens(tokens)
      end

      private

      def tokens
        return 0 unless transcript && File.file?(transcript)

        cache = ContextBaseCache.new
        entry = scan(cache.entry(transcript))
        cache.store(transcript, entry)
        entry['base'] || 0
      end

      def transcript
        @session['transcript_path']
      end

      def scan(entry)
        offset, base = resume(entry)
        each_line_from(offset) do |line|
          offset, base = advance(line, offset, base)
        end
        { 'offset' => offset, 'base' => base }
      end

      def each_line_from(offset, &block)
        File.open(transcript, 'rb') do |file|
          file.seek(offset)
          file.each_line(&block)
        end
      end

      def advance(line, offset, base)
        return [offset, base] unless line.end_with?("\n")

        [offset + line.bytesize, next_base(line, base)]
      end

      def resume(entry)
        return [0, nil] unless fits?(entry)

        entry.values_at('offset', 'base')
      end

      def fits?(entry)
        entry.is_a?(Hash) && offset?(entry['offset']) && base?(entry['base'])
      end

      def offset?(offset)
        offset.is_a?(Integer) && offset.between?(0, File.size(transcript))
      end

      def base?(base)
        base.nil? || base.is_a?(Integer)
      end

      def next_base(line, base)
        return base unless parse?(line, base)

        record = parse(line)
        return base unless record

        clear?(record) ? nil : base || assistant_tokens(record)
      end

      def parse?(line, base)
        line.include?(CLEAR) || (base.nil? && line.include?(ASSISTANT))
      end

      def parse(line)
        JSON.parse(line)
      rescue JSON::ParserError
        nil
      end

      def clear?(record)
        record['type'] == 'user' &&
          typed_text(record).any? { |text| text.include?(CLEAR) }
      end

      def typed_text(record)
        content = record.dig('message', 'content')
        return [content] if content.is_a?(String)
        return [] unless content.is_a?(Array)

        blocks = content.grep(Hash).select { |block| block['type'] == 'text' }
        blocks.map { |block| block['text'].to_s }
      end

      def assistant_tokens(record)
        usage = record.dig('message', 'usage') if record['type'] == 'assistant'
        tokens = usage && usage_tokens(usage)
        tokens if tokens&.positive?
      end

      def usage_tokens(usage)
        direct = sum_tokens(usage)
        return direct unless direct.zero? && usage['iterations']

        usage['iterations'].sum { |step| sum_tokens(step) }
      end

      def sum_tokens(usage)
        TOKEN_KEYS.sum { |key| usage[key].to_i }
      end
    end
  end
end
