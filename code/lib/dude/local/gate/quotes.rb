module Dude
  module Local
    module Gate
      class Quotes
        COMMENT = /(?<![^\s;&|()])#[^\n]*/
        QUOTE = /'[^']*'|"(?:\\.|[^"\\])*"/
        INNER = /\((?:[^()'"]|#{QUOTE})*\)/
        MIDDLE = /\((?:[^()'"]|#{QUOTE}|#{INNER})*\)/
        PAREN = /\((?:[^()'"]|#{QUOTE}|#{MIDDLE})*\)/
        DOUBLE = /"(?:\\.|\$#{PAREN}|[^"\\])*"/
        PART = /#{COMMENT}|\\.|#{DOUBLE}|'[^']*'|[^'"\\#]+|./m
      end
    end
  end
end
