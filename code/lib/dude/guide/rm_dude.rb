require_relative '../dudes/park'
require_relative '../refusal'
require_relative 'failed'
require_relative 'named'
require_relative 'typed'

module Dude
  module Guide
    class RmDude
      include Named

      ON = 'This stops %s and strikes it through in dude ls. ' \
           'To get it back, type %s -rm. y/n'
      OFF = 'This strikes %s through in dude ls. ' \
            'To get it back, type %s -rm. y/n'

      def initialize(words)
        @words = words
      end

      def question
        asked { text }
      end

      private

      def verb = 'rm'

      def back = @words == ['rm'] ? 'dude' : "dude #{name}"

      def text
        refuse(Typed.refusal(@words)) unless name
        format(running?(target) ? ON : OFF, name, back)
      rescue Refusal => e
        raise Failed, "#{e.message}\n"
      end

      def running?(dude)
        Dudes::Park.new(dude.name, dude.id).live?
      end
    end
  end
end
