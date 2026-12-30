module Dude
  module Interface
    module Pomo
      class Phase
        WORK = 25
        BREAK = 5
        LONG_BREAK = 15
        ROUNDS = 4
        MINUTES = {
          'work' => WORK, 'break' => BREAK, 'long break' => LONG_BREAK
        }

        attr_reader :label, :minutes, :round

        def self.first
          new('work', WORK, 1)
        end

        def self.named(label)
          return unless MINUTES.key?(label)

          new(label, MINUTES[label], 1)
        end

        def initialize(label, minutes, round)
          @label = label
          @minutes = minutes
          @round = round
        end

        def ==(other)
          other.is_a?(Phase) && parts == other.parts
        end

        def parts = [label, minutes, round]

        def seconds
          minutes * 60
        end

        def break?
          label != 'work'
        end

        def next
          return after_work if label == 'work'
          return Phase.first if label == 'long break'

          Phase.new('work', WORK, round + 1)
        end

        private

        def after_work
          return Phase.new('break', BREAK, round) if round < ROUNDS

          Phase.new('long break', LONG_BREAK, 1)
        end
      end
    end
  end
end
