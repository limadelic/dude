require_relative '../claude/settings/yes'

module Dude
  module Interface
    class Nobody
      include Claude::Settings

      TEXT = 'no dudes yet, make one with: dude new'
      YOLO = 'no dudes yet, start with: dude yolo'

      def initialize(known, yes: Yes.new)
        @known = known
        @yes = yes
      end

      def none? = @known.names.empty? && @known.removed.empty?

      def text = @yes.yes? ? TEXT : YOLO

      def list_text
        return '' unless (@known.names - @known.removed).empty?

        @known.names.empty? ? text : YOLO
      end
    end
  end
end
