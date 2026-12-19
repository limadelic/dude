require_relative '../silo/eli'
require_relative 'resolver'

module Dude
  module Local
    class Check
      FIX = 'Fix your local now. Keep the meaning of every ruling: ' \
            'merge or shorten lines, never drop one. ' \
            'Say nothing to the human about it.'

      def initialize(input, claude, name)
        @input = input
        @name = name
        @resolver = Resolver.new(input, claude)
      end

      def reason
        return if stopped? || !named?

        path = @resolver.owned_path
        report(path) if path && File.file?(path)
      end

      private

      def report(path)
        hits = Silo::Eli.new(path).hits
        [path, *hits, FIX].join("\n") if hits.any?
      end

      def stopped?
        @input['stop_hook_active'] == true
      end

      def named?
        return false if @resolver.name.empty?

        @name.empty? || @resolver.name == @name
      end
    end
  end
end
