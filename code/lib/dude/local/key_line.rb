require_relative 'section'

module Dude
  module Local
    class KeyLine
      TODO = 'Todo'
      LEVEL = '##'
      DEPTH = '#{1,2}'

      def initialize(text, key, words)
        @lines = text.lines
        @lines[-1] = "#{@lines[-1]}\n" if unended?
        @prefix = /\A- #{Regexp.escape(key)}: /
        @entry = "- #{key}: #{words}\n"
      end

      def call
        return replaced.join if @lines.any? { |line| line.match?(@prefix) }

        inserted.join
      end

      private

      def unended? = @lines.any? && !@lines.last.end_with?("\n")

      def replaced
        @lines.map { |line| line.match?(@prefix) ? @entry : line }
      end

      def inserted
        section = Section.new(@lines, TODO, LEVEL, DEPTH)
        return [*@lines, "\n", "## #{TODO}\n", @entry] unless section.start

        filled = section.body.reject { |i| @lines[i].strip.empty? }.last
        @lines.dup.insert(filled ? filled + 1 : section.start + 1, @entry)
      end
    end
  end
end
