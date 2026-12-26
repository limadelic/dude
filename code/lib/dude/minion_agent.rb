module Dude
  class MinionAgent
    BACKGROUND = 'send the minion in the background'.freeze
    FORK = 'send a haiku minion, not a fork'.freeze

    def initialize(input)
      @input = input
    end

    def reason
      return unless @input.is_a?(Hash)
      return BACKGROUND unless @input['run_in_background'] == true

      FORK if @input['subagent_type'] == 'fork'
    end
  end
end
