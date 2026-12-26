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

      def initialize(flags = [], pick: ->(texts) { texts.sample })
        @sound = !flags.include?('-sound')
        @msg = !flags.include?('-msg')
        @pick = pick
      end

      def calls(label)
        list = []
        list << ['afplay', SOUND] if @sound
        list << ['osascript', '-e', script(label)] if @msg
        list
      end

      def ring(phase)
        calls(phase.label).each { |argv| Child.capture2(*argv) }
      end

      private

      def script(label)
        "display dialog \"#{body(label)}\" with title \"#{TITLE}\" " \
          'buttons {"OK"} default button "OK" giving up after 300'
      end

      def body(label)
        "         TIME TO #{@pick.call(words(label))}"
      end

      def words(label)
        label.include?('break') ? WORK_MSGS : BREAK_MSGS
      end
    end
  end
end
