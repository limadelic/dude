require_relative 'section'
require_relative 'text'

module Dude
  module Local
    class Body
      HEADINGS = {
        'riley' => 'Riley', 'todo' => 'Todo', 'todos' => 'Todo',
        'rules' => 'Rules', 'plans' => 'Plans', 'cards' => 'Cards'
      }
      LEVEL = '##'
      DEPTH = '#{1,2}'

      def initialize(path, verb)
        @path = path
        @heading = HEADINGS.fetch(verb)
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
