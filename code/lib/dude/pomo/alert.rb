require_relative '../child'

module Dude
  module Pomo
    class Alert
      SOUND = '/System/Library/Sounds/Glass.aiff'
      TITLE = '🍅  POMO'
      WORK_MSGS = [
        'FOCUS 🎯', 'LOCK IN 🔒', 'GRIND 🔥', 'BUILD 🧱', 'SHIP 🚀',
        'CREATE 🎨', 'CRUSH IT 💪', 'ZONE IN 🧠', 'EXECUTE ⚡', 'DELIVER 📦'
      ]
      BREAK_MSGS = [
        'REFRESH 🔋', 'BREATHE 🧘', 'UNWIND 🌊', 'STRETCH 🤸', 'HYDRATE 💧',
        'REST 😌', 'RECHARGE ⚡', 'CHILL 🧊', 'DECOMPRESS 🎈', 'RESET 🔄'
      ]

      def initialize(flags = [])
        @sound = !flags.include?('-sound')
        @msg = !flags.include?('-msg')
      end

      def ring(phase)
        Child.capture2('afplay', SOUND) if @sound
        Child.capture2('osascript', '-e', script(phase)) if @msg
      end

      private

      def script(phase)
        "display dialog \"#{body(phase)}\" with title \"#{TITLE}\" " \
          'buttons {"OK"} default button "OK" giving up after 300'
      end

      def body(phase)
        "         TIME TO #{words(phase).sample}"
      end

      def words(phase)
        phase.label.include?('break') ? WORK_MSGS : BREAK_MSGS
      end
    end
  end
end
