require_relative 'sentence'

module Dude
  module Grammar
    def self.everybody(...) = Everybody.new(...)

    class Everybody
      def initialize(terms)
        @terms = terms
      end

      def call
        @terms.any? && @terms.all? { |term| wide?(term) }
      end

      private

      def wide?(term)
        term.minus? || term.kind == 'ls' || term.kind.match?(/\A[*?]*\*[*?]*\z/)
      end
    end
  end
end
