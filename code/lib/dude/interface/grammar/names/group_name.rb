require_relative '../command_shapes'
require_relative '../sentence'
require_relative '../../../dudes/no_dude'
require_relative '../../../dudes/parentage'

module Dude
  module Interface
    module Grammar
      module Names
        class GroupName
          MARK = Dudes::Parentage::MARK
          NoDude = Dudes::NoDude
          NUMBER = CommandShapes::NUMBER
          MINUS = Sentence::MINUS

          def initialize(names)
            @names = names
          end

          def named(group, marked: false)
            full = group.join(' ')
            joined = group.join(MARK)
            return full if @names.include?(full)
            return joined if group.size == 2 && @names.include?(joined)

            role(group[0]) if group.one? && (marked || plain_word?(group[0]))
          end

          private

          def plain_word?(word)
            !Sentence.known?(word) && !word.include?('*') &&
              !word.match?(MINUS) && !word.match?(NUMBER)
          end

          def role(word)
            ends = [".#{word}", "⑂ #{word}"]
            found = @names.select { |name| name.end_with?(*ends) }
            return found.first if found.one?

            raise NoDude.unknown(word) if found.empty?

            raise Refusal,
              "more than one dude named #{word}: #{found.join ', '}"
          end
        end
      end
    end
  end
end
