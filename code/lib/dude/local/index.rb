require_relative 'key/section'

module Dude
  module Local
    def self.heading(...) = Index.heading(...)
    def self.index = Index
    def self.row(...) = Index.row(...)

    class Index
      def self.heading = HEADING
      def self.row = ROW

      HEADING = 'Locals'
      ROW = /^- ([^:\n]+): (.+)$/
      NOTE = / \(.*\)\z/
      PLACEHOLDER = /<[^>]*>/

      def self.local?(entry)
        entry.strip.end_with?('.md')
      end

      def initialize(text)
        @lines = text.lines
        @section = Key::Section.new(@lines, HEADING)
      end

      def rows
        body.scan(ROW).to_h { |name, entry| [strip_note(name), entry] }
      end

      def locals
        rows.select { |_, entry| Index.local?(entry) }
      end

      def key(candidates)
        candidates.find { |candidate| locals.key?(candidate) } ||
          locals.keys.find { |row| matches?(row, candidates) }
      end

      def entry(candidates)
        locals[key(candidates)]
      end

      def line(key)
        position = @lines[@section.body].index { |row| row_key(row) == key }
        @section.start + position + 2
      end

      private

      def body
        @lines[@section.body].join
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
