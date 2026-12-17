module Dude
  module Local
    class Index
      LOCALS = /^# Locals\n(.*?)(?=^#+(\s|$)|\z)/m
      ROW = /^- ([^:\n]+): (.+)$/
      NOTE = / \(.*\)\z/
      PLACEHOLDER = /<[^>]*>/

      def self.local?(entry)
        entry.strip.end_with?('.md')
      end

      def initialize(text)
        @text = text
      end

      def rows
        body.scan(ROW).to_h { |name, entry| [strip_note(name), entry] }
      end

      def locals
        rows.select { |_, entry| Index.local?(entry) }
      end

      def rulings
        @text.sub(LOCALS, '')
      end

      def key(candidates)
        candidates.find { |candidate| locals.key?(candidate) } ||
          locals.keys.find { |row| matches?(row, candidates) }
      end

      def entry(candidates)
        locals[key(candidates)]
      end

      def line(key)
        before = @text[0, @text.match(LOCALS).begin(1)].count("\n")
        position = body.lines.index { |row| row_key(row) == key }
        before + position + 1
      end

      private

      def body
        @text[LOCALS, 1].to_s
      end

      def row_key(row)
        name = row[ROW, 1]
        strip_note(name) if name
      end

      def strip_note(name)
        name.sub(NOTE, '')
      end

      def matches?(row, candidates)
        candidates.any? { |candidate| pattern(row).match?(candidate) }
      end

      def pattern(row)
        Regexp.new("\\A#{Regexp.escape(row).gsub(PLACEHOLDER, '.+')}\\z")
      end
    end
  end
end
