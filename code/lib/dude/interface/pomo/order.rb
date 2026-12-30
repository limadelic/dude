require_relative 'phase'

module Dude
  module Interface
    module Pomo
      class Order
        MINUTES = Phase::MINUTES
        FLAGS = %w[-sound -msg]
        KNOWN = FLAGS + MINUTES.keys
        USAGE = 'Usage: dude pomo [work|break|long break] [-sound] [-msg]'
        attr_reader :flags, :label

        def initialize(words)
          @flags, names = words.partition { |word| word.start_with?('-') }
          @label = names.empty? ? 'work' : names.join(' ')
        end

        def phase
          Phase.named(label)
        end

        def unknown
          [*flags, label].find { |word| !KNOWN.include?(word) }
        end

        def error
          "pomo does not know #{unknown}\n#{USAGE}"
        end
      end
    end
  end
end
