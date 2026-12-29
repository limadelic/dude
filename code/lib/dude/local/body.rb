require_relative '../eli'
require_relative 'key/section'
require_relative 'text'

module Dude
  module Local
    class Body
      Section = Key::Section

      ALIASES = { 'todos' => 'todo' }
      LEVEL = '##'
      DEPTH = '#{1,2}'

      def self.sections = @sections ||= Dude.eli.sections('local')
      def self.words(names = sections) = [*names.map(&:downcase), *ALIASES.keys]

      def self.heading(word, names = sections)
        names.find { |name| name.casecmp?(ALIASES.fetch(word, word)) }
      end

      def initialize(path, verb)
        @path = path
        @heading = self.class.heading(verb)
      end

      def lines
        return [] unless @path

        text = Text.read(@path).lines
        body = text[Section.new(text, @heading, LEVEL, DEPTH).body]
        trim(trim(body).reverse).reverse
      end

      private

      def trim(lines) = lines.drop_while { |line| line.strip.empty? }
    end
  end
end
