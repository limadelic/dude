require_relative '../../../refusal'

module Dude
  module Interface
    module Grammar
      class Sentence
        module Alone
          ALONE = 'all stands alone, try: dude all COMMAND'
          RM = '-rm takes one dude at a time: name one'

          def self.refuse(terms, words)
            all = terms.find { |term| term.kind == 'all' }
            raise Refusal, ALONE if all && (terms.size > 1 || all.minus)
            raise Refusal, RM if words.first(2) == %w[all -rm]
          end
        end
      end
    end
  end
end
