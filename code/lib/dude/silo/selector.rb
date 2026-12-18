module Dude
  module Silo
    class Selector
      VERBS = %w[on off wake sort]
      SEGMENTS = /[.⑂\s]+/

      def self.named?(name, words)
        segments = name.split(SEGMENTS)
        words.all? { |word| segments.include?(word) }
      end

      attr_reader :names, :doms

      def initialize(words, types)
        @types = types
        @doms, @kinds, @names = [], [], []
        @usage = false
        parse(words)
      end

      def usage?
        @usage
      end

      def contradictory?
        @doms.uniq.size > 1 || @kinds.uniq.size > 1
      end

      def dom
        @doms.first
      end

      def type
        @kinds.first
      end

      def options
        { dom: dom, names: names }.reject { |_, value| Array(value).empty? }
      end

      private

      def parse(words)
        rest = words.dup
        take(rest.shift, rest) until rest.empty?
      end

      def take(word, rest)
        return take_dom(rest.shift) if word == 'dom'
        return @usage = true if VERBS.include?(word)

        kind = kind_of(word)
        kind ? @kinds << kind : @names << word
      end

      def kind_of(word)
        @types.find { |known| "#{known}s" == word }
      end

      def take_dom(name)
        return @usage = true if name.nil? || VERBS.include?(name)

        @doms << name
      end
    end
  end
end
