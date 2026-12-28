require_relative 'text'

module Dude
  module Local
    def self.field(...) = Field.new(...)

    class Field
      def initialize(path, key)
        @path = path
        @key = key
      end

      def text
        return unless @path

        Local.text.read(@path)[/^- #{@key}: (.+)$/, 1]
      end
    end
  end
end
