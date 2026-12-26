require_relative '../dudes/resume_flags'
require_relative '../dudes/start'

module Dude
  module Guide
    class RespawnMode
      TEXT = 'This starts %s again'
      TAIL = '. dude passes no permission mode: Claude can use the saved ' \
        'one (%s) or the one in its settings (%s). y/n'

      def self.saved(list)
        return Dudes::ResumeFlags::BYPASS if list.include?(Dudes::Start::SKIP)

        Dudes::ResumeFlags.mode_of(list)
      end

      def initialize(name, saved, settings)
        @name = name
        @saved = saved
        @settings = settings
      end

      def question = format(TEXT, @name) + tail

      def tail = format(TAIL, word(@saved), word(@settings))

      private

      def word(mode)
        return 'not known' if mode == :unknown
        return 'prompts on' if mode == 'default'

        mode == Dudes::ResumeFlags::BYPASS ? 'no prompts' : mode
      end
    end
  end
end
