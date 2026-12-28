require_relative '../shell'
require_relative 'dice'

module Dude
  module Pomo
    class Alert
      include Shell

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

      def initialize(flags = [], dice: Dice)
        @sound = !flags.include?('-sound')
        @msg = !flags.include?('-msg')
        @dice = dice
      end

      def calls(phase)
        list = []
        list << ['afplay', SOUND] if @sound
        list << ['osascript', '-e', script(phase)] if @msg
        list
      end

      def ring(phase)
        calls(phase).each { |argv| capture2(*argv) }
      end

      private

      def script(phase)
        "display dialog \"#{body(phase)}\" with title \"#{TITLE}\" " \
          'buttons {"OK"} default button "OK" giving up after 300'
      end

      def body(phase)
        "         TIME TO #{@dice.pick(words(phase))}"
      end

      def words(phase)
        phase.break? ? WORK_MSGS : BREAK_MSGS
      end
    end
  end
end
