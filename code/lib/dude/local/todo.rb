require_relative 'section'
require_relative 'text'

module Dude
  module Local
    class Todo
      NAME = 'Todo'
      LEVEL = '##'
      DEPTH = '#{1,2}'

      def initialize(path)
        @path = path
      end

      def lines
        return [] unless @path

        text = Text.read(@path).lines
        text[Section.new(text, NAME, LEVEL, DEPTH).body]
      end
    end
  end
end
