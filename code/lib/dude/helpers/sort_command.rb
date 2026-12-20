require_relative '../dom/sort'
require_relative 'targets'

module Dude
  module Helpers
    class SortCommand
      def initialize(words, registry)
        @words = words
        @registry = registry
      end

      def call
        doms.each { |dom| Dude::Dom::Sort.new(dom).call }
      end

      private

      def doms
        Targets.new(@words, @registry).call.map(&:dom).compact.uniq
      end
    end
  end
end
