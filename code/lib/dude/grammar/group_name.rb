require_relative 'command_shapes'
require_relative 'sentence'
require_relative '../dudes/no_dude'

module Dude
  module Grammar
    class GroupName
      NoDude = Dudes::NoDude
      NUMBER = CommandShapes::NUMBER
      MINUS = Sentence::MINUS

      def initialize(names)
        @names = names
      end

      def named(group, marked: false)
        full = group.join(' ')
        joined = group.join(' ⑂ ')
        return full if @names.include?(full)
        return joined if group.size == 2 && @names.include?(joined)

        role(group.first) if group.one? && (marked || plain_word?(group.first))
      end

      private

      def plain_word?(word)
        !Sentence.known?(word) && !word.include?('*') &&
          !word.match?(MINUS) && !word.match?(NUMBER)
      end

      def role(word)
        found = @names.select { |name| name.end_with?(".#{word}", "⑂ #{word}") }
        return found.first if found.one?

        raise NoDude, "no dude named #{word}" if found.empty?

        raise Refusal, "more than one dude named #{word}: #{found.join(', ')}"
      end
    end
  end
end
