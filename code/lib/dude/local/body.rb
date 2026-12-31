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

      def self.sections = @sections ||= Eli.sections
      def self.words(names = sections) = [*names.map(&:downcase), *ALIASES.keys]

      def self.section_of(word) = ALIASES.fetch(word, word)

      def self.numbered?(word) = Eli.numbered?(heading(word))

      def self.heading(word, names = sections)
        names.find { |name| name.casecmp?(section_of(word)) }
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
