module Dude
  module Grammar
    class Sentence
      module Message
        def self.pair?(args) = args.size == 2 && args.last.include?(' ')
      end
    end
  end
end
