require_relative '../../claude/failure/busy'
require_relative 'park'
require_relative '../moves/trash/bin'

module Dude
  module Dudes
    module Sleep
      class Retire
        Bin = Dudes::Moves::Trash::Bin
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

        def mark = Bin.new(@name, @id).call
      end
    end
  end
end
