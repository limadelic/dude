require_relative 'section'
require_relative 'text'

module Dude
  module Local
    class Body
      HEADINGS = {
        'riley' => 'Riley', 'todo' => 'Todo', 'todos' => 'Todo',
        'rules' => 'Rules', 'plans' => 'Plans'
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
        body.reverse.drop_while { |line| line.strip.empty? }.reverse
      end
    end
  end
end
