module Dude
  class Compact
    class Rulings
      HEADING = '## Rulings'
      DATE = /\A[A-Z][a-z]{2} \d{1,2}/
      STAMP = /\A[A-Z][a-z]{2} \d{1,2} \d{1,2}:\d{2} [AP]M:? /
      NEWLINE = "\n"

      def initialize(local)
        @local = local
      end

      def add(fresh, learned)
        lines = fresh.filter_map do |uuid, row|
          entry = learned[uuid.to_s]
          line(row, entry['text']) if entry && entry['ruling']
        end
        append(lines) if lines.any? && @local
      end

      private

      def line(row, text)
        "- the human, #{row[DATE]}: \"#{text.sub(STAMP, '')}\""
      end

      def append(lines)
        head = heading? ? '' : "#{NEWLINE}#{HEADING}#{NEWLINE}"
        body = lines.map { |line| "#{line}#{NEWLINE}" }.join
        File.write(@local, head + body, mode: 'a')
      end

      def heading?
        File.read(@local).include?(HEADING)
      rescue SystemCallError
        false
      end
    end
  end
end
