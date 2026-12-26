require 'json'
require_relative 'color_dude'
require_relative 'failed'
require_relative 'live'
require_relative 'new_dude'
require_relative 'off_dude'
require_relative 'on_dude'
require_relative 'question'
require_relative 'reject'
require_relative 'rm_dude'
require_relative 'typed'
require_relative 'unrm_dude'

module Dude
  module Guide
    class Consent
      TYPE = { 'Content-Type' => 'application/json' }
      VERBS = {
        'new' => NewDude, 'on' => OnDude, 'off' => OffDude,
        'color' => ColorDude, 'rm' => RmDude, '-rm' => UnrmDude
      }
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
        text = question_of(line)
        code = @question.ask(line, text)
        raise Reject.new(428, JSON.generate(question: text, code:), TYPE)
      end

      def agreed(line, code)
        text = @question.take(line, code)
        same = text && current(line) == text
        same ? Typed.split(line) : raise(Reject.new(410, GONE))
      end

      def current(line)
        question_of(line)
      rescue Failed
        nil
      end

      def question_of(line)
        return Live::ASK if line == Live::LINE

        words = Typed.split(line)
        verb = VERBS.fetch(verb_of(words)) { refuse(words) }
        verb.new(words).question
      end

      def verb_of(words)
        return words.first if VERBS.key?(words.first)

        words[-2] == 'color' ? 'color' : words.last
      end

      def refuse(words)
        raise Reject.new(422, Typed.refusal(words))
      end
    end
  end
end
