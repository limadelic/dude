module Dude
  class Minion
    class Model
      FRONT = /\A---\n(.*?)\n---\n/m
      LINE = /^model:\s*(\S+)/

      def initialize(asked, text)
        @asked = asked
        @text = text
      end

      def allowed?
        @text.nil? || cheap?
      end

      private

      def cheap?
        case family(@asked)
        when 'haiku' then true
        when nil then %w[haiku opus].include?(written)
        when 'opus' then written == 'opus'
        end
      end

      def written
        family(@text[FRONT, 1]&.[](LINE, 1))
      end

      def family(id)
        %w[haiku opus].find { id.to_s.include?(_1) } || id
      end
    end
  end
end
