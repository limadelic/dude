require_relative 'text'

module Dude
  module Local
    class Role
      LINE = /^- role: (.+)$/

      def initialize(path)
        @path = path
      end

      def text
        return unless @path

        Text.read(@path)[LINE, 1]
      end
    end
  end
end
