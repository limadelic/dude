module Dude
  module Local
    class Riley
      LINE = /\A(-\s*)?Riley:/i
      HEADING = '## Riley'
      TITLE = /\A#+( |\z)/
      OPEN = /\A\s*(`{3,}(?!.*`)|~{3,})/
      CLOSE = /\A\s*(`{3,}|~{3,})\s*\z/

      def initialize(path)
        @path = path
      end

      def line
        return unless @path

        body_text = body(File.read(@path).split("\n")).join("\n")
        body_text unless body_text.empty?
      rescue SystemCallError
        nil
      end

      private

      def body(lines)
        titles = titled(lines)
        start = titles.find { |index| lines[index].rstrip == HEADING }
        return [] unless start

        stop = titles.find { |index| index > start } || lines.length
        trim(lines[(start + 1)...stop].map(&:rstrip))
      end

      def titled(lines)
        outside = outside_fence(lines)
        lines.each_index.select do |index|
          outside[index] && lines[index].rstrip.match?(TITLE)
        end
      end

      def outside_fence(lines)
        fence = nil
        lines.map do |row|
          fence, outside = next_fence(fence, row)
          outside
        end
      end

      def next_fence(fence, row)
        return [row[OPEN, 1], true] unless fence

        [closes?(fence, row) ? nil : fence, false]
      end

      def closes?(fence, row)
        mark = row[CLOSE, 1]
        mark && mark[0] == fence[0] && mark.length >= fence.length
      end

      def trim(rows)
        rows.drop_while(&:empty?).reverse.drop_while(&:empty?).reverse
      end
    end
  end
end
