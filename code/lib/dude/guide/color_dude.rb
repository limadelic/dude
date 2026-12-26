require_relative '../dudes/paint'
require_relative '../helpers/attempt'
require_relative '../helpers/targets'
require_relative '../refusal'
require_relative 'failed'
require_relative 'named'
require_relative 'typed'

module Dude
  module Guide
    class ColorDude
      include Named

      TEXT = 'This changes the color of %s to %s. y/n'
      AWAY = 'This takes the color of %s away. y/n'

      def initialize(words)
        @words = words
      end

      def question
        asked do
          check
          text
        end
      end

      private

      def verb = 'color'

      def color = @words.last

      def text
        return format(AWAY, name) if color == 'default'

        format(TEXT, name, color)
      end

      def one_name
        return 'dude' if @words == ['color', color]

        rest = @words - ['color', color]
        rest[0] if rest.size == 1 && fits?(rest[0])
      end

      def check
        refuse(Typed.refusal(@words)) unless name && paint?
        dude = target
        no_session unless Dudes::Paint.job_of(dude.id)
      rescue Refusal => e
        raise Failed, "#{e.message}\n"
      end

      def no_session = raise(Failed, "#{Helpers::Attempt.line(name)}\n")

      def paint? = Dudes::Paint::COLOR.match?(color)
    end
  end
end
