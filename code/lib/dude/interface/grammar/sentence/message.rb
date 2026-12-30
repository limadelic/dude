module Dude
  module Interface
    module Grammar
      class Sentence
        module Message
          def self.pair?(args) = args.size == 2 && args.last.include?(' ')

          def self.quoted?(args, known)
            args.size > 1 && args.last.include?(' ') && !known.(args.last)
          end
        end
      end
    end
  end
end
