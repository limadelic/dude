module Dude
  module Local
    class Riley
      LINE = /\A(-\s*)?Riley:/i
      HEADING = '## Riley'
      TITLE = /\A#+( |\z)/
      FENCE = /\A\s*(```|~~~)/

      def initialize(path)
        @path = path
      end

      def line
        return unless @path

        text = body(File.read(@path).split("\n")).join("\n")
        text unless text.empty?
      rescue SystemCallError
        nil
      end

      private

      def body(lines)
        titles = titled(lines)
        start = titles.find { |i| lines[i].rstrip == HEADING }
        return [] unless start

        stop = titles.find { |i| i > start } || lines.length
        trim(lines[(start + 1)...stop].map(&:rstrip))
      end

      def titled(lines)
        open = outside_fence(lines)
        lines.each_index.select { |i| open[i] && lines[i].rstrip.match?(TITLE) }
      end

      def outside_fence(lines)
        marks = lines.map { |text| text.match?(FENCE) }
        marks.each_index.map { |i| !marks[i] && marks[0...i].count(true).even? }
      end

      def trim(rows)
        rows.drop_while(&:empty?).reverse.drop_while(&:empty?).reverse
      end
    end
  end
end
