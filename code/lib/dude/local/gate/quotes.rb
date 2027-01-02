require 'shellwords'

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

        def self.uncomment(text)
          text.scan(PART).reject { _1.start_with?('#') }.join
        end

        def self.unquote(token)
          Shellwords.split(token).first.to_s
        end
      end
    end
  end
end
