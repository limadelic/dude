require_relative 'model'

module Dude
  class Minion
    class Agent
      BACKGROUND = 'send the minion in the background'
      FORK = 'send a haiku minion, not a fork'
      MODEL = 'send the minion with model haiku'

      def initialize(input, definitions)
        @input = input
        @definitions = definitions
      end

      def reason
        return unless @input.is_a?(Hash)
        return BACKGROUND if @input['run_in_background'] == false
        return FORK if @input['subagent_type'] == 'fork'

        MODEL unless model.allowed?
      end

      private

      def model
        text = @definitions.text(@input['subagent_type'])
        Model.new(@input['model'], text)
      end
    end
  end
end
