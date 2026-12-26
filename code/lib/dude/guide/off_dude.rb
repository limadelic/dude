require_relative '../dudes/park'
require_relative '../helpers/switch_command'
require_relative '../refusal'
require_relative 'failed'
require_relative 'named'
require_relative 'typed'

module Dude
  module Guide
    class OffDude
      include Named

      TEXT = 'This stops %s. To start it again, type %s on. y/n'

      def initialize(words)
        @words = words
      end

      def question
        asked do
          check
          format(TEXT, name, back)
        end
      end

      private

      def verb = 'off'

      def back = bare? ? 'dude' : "dude #{name}"

      def bare? = @words == ['off']

      def check
        refuse(Typed.refusal(@words)) unless name

        dude = target
        already unless running?(dude)
      rescue Refusal => e
        raise Failed, "#{e.message}\n"
      end

      def already
        raise Failed.new("#{Helpers::SwitchCommand.already(name)}\n", 0)
      end

      def running?(dude)
        Dudes::Park.new(dude.name, dude.id).live?
      end
    end
  end
end
