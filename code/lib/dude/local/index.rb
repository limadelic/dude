module Dude
  module Local
    class Index
      LOCALS = /^# Locals\n(.*?)(?=^#+(\s|$)|\z)/m
      ROW = /^- ([^:\n]+): (.+)$/

      def self.local?(entry)
        entry.strip.end_with?('.md')
      end

      def initialize(text)
        @text = text
      end

      def rows
        body.scan(ROW).to_h
      end

      def locals
        rows.select { |_, entry| Index.local?(entry) }
      end

      def key(candidates)
        candidates.find { |candidate| locals.key?(candidate) }
      end

      def non_path(candidates)
        candidates.find do |candidate|
          rows.key?(candidate) && !Index.local?(rows[candidate])
        end
      end

      def line(key)
        before = @text[0, @text.match(LOCALS).begin(1)].count("\n")
        position = body.lines.index { |row| row.start_with?("- #{key}: ") }
        before + position + 1
      end

      private

      def body
        @text[LOCALS, 1].to_s
      end
    end
  end
end
