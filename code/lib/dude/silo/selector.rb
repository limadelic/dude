require_relative '../nags/list'
require_relative '../loops/list'

module Dude
  module Silo
    class Selector
      VERBS = %w[on off wake sort]
      SOURCES = { 'nags' => Dude::Nags::List, 'loops' => Dude::Loops::List }
      FILTERS = SOURCES.keys

      def self.kept?(name, silos, globs, sets = [])
        (silos.empty? || silos.include?(name)) &&
          globs.all? { |glob| File.fnmatch(glob, name) } &&
          sets.all? { |set| set.include?(name) }
      end

      attr_reader :silos, :globs, :doms, :filters

      def initialize(words, types)
        @types = types
        @doms, @kinds, @silos, @globs, @filters = [], [], [], [], []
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
        @silos.any? || @globs.any? || @filters.any?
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
      end

      def take(word, rest)
        return take_dom(rest.shift) if word == 'dom'
        return take_silo(rest.shift) if word == 'silo'
        return @filters << word if FILTERS.include?(word)
        return @usage = true if VERBS.include?(word)

        take_plural(word, rest)
      end

      def take_plural(word, rest)
        kind = kind_of(word)
        return @usage = true unless kind || word == 'silos'

        @kinds << kind if kind
        @globs << rest.shift if rest.first&.include?('*')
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
