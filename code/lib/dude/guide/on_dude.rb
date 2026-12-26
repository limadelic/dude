require_relative 'failed'
require_relative 'named'
require_relative 'start_mode'
require_relative 'start_tail'
require_relative 'typed'

module Dude
  module Guide
    class OnDude
      include Named

      FREE_TAIL = StartTail::FREE_WORDS
      START = 'This starts %s%s'

      def initialize(words)
        @words = words
      end

      def question
        asked { answer }
      end

      private

      def answer
        dude = check
        start = start_of(dude)
        no_folder unless start.routed?
        start.respawn&.question || format(START, name, start.tail)
      end

      def verb = 'on'

      def check
        refuse(Typed.refusal(@words)) unless name

        target.tap { |dude| check_dude(dude) }
      rescue Refusal => e
        raise Failed, "#{e.message}\n"
      end

      def check_dude(dude)
        no_session unless dude.id
        already if start_of(dude).route.live
      end

      def already = raise(Failed.new("#{name} is on already\n", 0))

      def no_session = raise(Failed, "#{Helpers::Attempt.line(name)}\n")

      def no_folder = raise(Dudes::Claude::Failed, 'no folder')

      def start_of(dude) = StartMode.new(name, dude.id, dude.dom, registry)
    end
  end
end
