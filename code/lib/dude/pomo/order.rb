require_relative 'phase'

module Dude
  module Pomo
    class Order
      FLAGS = %w[-sound -msg]
      KNOWN = FLAGS + Phase::MINUTES.keys
      USAGE = 'Usage: dude pomo [work|break|long break] [-sound] [-msg]'
      attr_reader :flags, :label

      def initialize(words)
        @flags, names = words.partition { |word| word.start_with?('-') }
        @label = names.empty? ? 'work' : names.join(' ')
      end

      def sound?
        !flags.include?('-sound')
      end

      def msg?
        !flags.include?('-msg')
      end

      def unknown
        [*flags, label].find { |word| !KNOWN.include?(word) }
      end

      def error
        "ERROR: pomo does not know #{unknown}\n#{USAGE}"
      end
    end
  end
end
