require_relative '../../claude/failure/busy'
require_relative '../roster'
require_relative 'park'

module Dude
  module Dudes
    module Sleep
      class Retire
        Failed = Claude::Failure::Failed
        Busy = Claude::Failure::Busy

        def initialize(name, id)
          @name = name
          @id = id
        end

        def call
          park
          mark
        end

        private

        def park
          Park.new(@name, @id, dead: true).call
        rescue Failed => e
          mark unless e.is_a?(Busy)
          raise
        end

        def mark
          Roster.new.remove('dudes', @name, @id)
        end
      end
    end
  end
end
