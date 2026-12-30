require_relative 'quiet'

module Dude
  module Interface
    module Pomo
      class Step
        def initialize(phase, now)
          @phase = phase
          @quiet = Quiet.new(now)
        end

        def phase = (@phase.next unless @quiet.evening?)

        def pause = (@quiet.lunch_end if @quiet.lunch?)
      end
    end
  end
end
