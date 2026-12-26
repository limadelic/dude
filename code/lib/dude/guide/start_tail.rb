require_relative '../dudes/resume_flags'

module Dude
  module Guide
    class StartTail
      FREE_WORDS = 'with no permission prompts: it changes files and runs ' \
        'commands without asking you. y/n'
      PROMPTS = ' with permission prompts on: it asks you before it makes ' \
        'a change that you did not allow yet. y/n'
      FREE = " #{FREE_WORDS}"
      MODE = ' in the permission mode %s. y/n'
      UNKNOWN = '. dude does not know its permission mode and passes none: ' \
        'Claude starts with its own settings. y/n'

      def initialize(mode)
        @mode = mode
      end

      def text
        return UNKNOWN if @mode.nil? || @mode == :unknown
        return PROMPTS if @mode == 'default'
        return FREE if @mode == Dudes::ResumeFlags::BYPASS

        format(MODE, @mode)
      end
    end
  end
end
