require 'json'
require_relative 'new_dude'
require_relative 'question'
require_relative 'reject'
require_relative 'typed'

module Dude
  module Guide
    class Consent
      TYPE = { 'Content-Type' => 'application/json' }
      GONE = "this question is over\n"

      def initialize(question = Question.new)
        @question = question
      end

      def words(line, code)
        Typed.words(line)
      rescue Reject
        code ? agreed(line, code) : ask(line)
      end

      private

      def ask(line)
        text = NewDude.new(Typed.split(line)).question
        code = @question.ask(line, text)
        raise Reject.new(428, JSON.generate(question: text, code:), TYPE)
      end

      def agreed(line, code)
        text = @question.take(line, code)
        same = text && NewDude.new(Typed.split(line)).question == text
        same ? Typed.split(line) : raise(Reject.new(410, GONE))
      end
    end
  end
end
