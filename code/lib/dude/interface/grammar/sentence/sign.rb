module Dude
  module Interface
    module Grammar
      class Sentence
        module Sign
          MINUS = /\A-(?!-|h\z)/

          def self.flag?(text) = text.match?(MINUS) && !message?(text)

          def self.message?(text) = text.match?(/\A[*-]/) && text.include?(' ')
        end
      end
    end
  end
end
