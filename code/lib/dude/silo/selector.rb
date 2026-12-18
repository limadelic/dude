module Dude
  module Silo
    class Selector
      VERBS = %w[on off wake sort]

      def self.kept?(name, silos, globs)
        (silos.empty? || silos.include?(name)) &&
          globs.all? { |glob| File.fnmatch(glob, name) }
      end

      attr_reader :silos, :globs, :doms

      def initialize(words, types)
        @types = types
        @doms, @kinds, @silos, @globs = [], [], [], []
        @plural = false
        @usage = false
        parse(words)
      end

      def usage?
        @usage
      end

      def contradictory?
        @doms.uniq.size > 1 || @kinds.uniq.size > 1
      end

      def filtered?
        @silos.any? || @globs.any?
      end

      def dom
        @doms.first
      end

      def type
        @kinds.first
      end

      def options
        { dom: dom, silos: silos, globs: globs }.compact
          .reject { |_, value| value.empty? }
      end

      private

      def parse(words)
        rest = words.dup
        take(rest.shift, rest) until rest.empty?
        @usage ||= @globs.any? && !@plural
      end

      def take(word, rest)
        return take_dom(rest.shift) if word == 'dom'
        return take_silo(rest.shift) if word == 'silo'
        return @usage = true if VERBS.include?(word)
        return @globs << word if word.include?('*')

        take_plural(word)
      end

      def take_plural(word)
        kind = kind_of(word)
        return @usage = true unless kind || word == 'silos'

        @plural = true
        @kinds << kind if kind
      end

      def kind_of(word)
        @types.find { |known| "#{known}s" == word }
      end

      def take_dom(name)
        return @usage = true if name.nil? || VERBS.include?(name)

        @doms << name
      end

      def take_silo(name)
        return @usage = true if name.nil? || VERBS.include?(name)

        @silos << name
      end
    end
  end
end
