require_relative 'resolver'

module Dude
  module Local
    class Line
      MISSING = ' (missing, create it)'
      RULE = 'Each ruling and the riley go there, word for word with the date.'

      def initialize(input, claude)
        @path = Resolver.new(input, claude).path
      end

      def call
        "Your local: #{@path}. #{RULE}#{missing}"
      end

      private

      def missing
        File.exist?(@path) ? '' : MISSING
      end
    end
  end
end
