module Dude
  module Interface
    module Grammar
      module Names
        class ForkLast
          def self.call(args)
            words = args.flat_map(&:split)
            return args unless words.size == 4 && words.first(2) == %w[new fork]

            [words[3], *words.first(3)]
          end
        end
      end
    end
  end
end
