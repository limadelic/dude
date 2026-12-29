module Dude
  module Grammar
    class Sentence
      module Message
        def self.pair?(args) = args.size == 2 && args.last.include?(' ')

        def self.quoted?(args, known)
          args.size > 1 && args.last.include?(' ') && !known.(args.last)
        end

        def self.whole(args, filters, known)
          return unless quoted?(args, known)

          front = args[0...-1].join(' ')
          return args if filters.key?(front.split.first)

          span = yield(front)
          ['@', *span, args.last] if span
        end
      end
    end
  end
end
