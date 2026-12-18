module Dude
  module Silo
    class Selector
      VERBS = %w[on off wake sort]
      NAMED = %w[core idol solo]

      def self.kept?(name, silos, globs, sets = [])
        (silos.empty? || silos.include?(name)) &&
          globs.all? { |glob| File.fnmatch(glob, name) } &&
          sets.all? { |set| set.include?(name) }
      end

      attr_reader :silos, :globs, :doms, :filters, :checks

      def initialize(words, types, known)
        @types = types
        @known = known
        @usage = @forks = false
        start
        parse(words)
      end

      def usage?
        @usage
      end

      def forks?
        @forks
      end

      def contradictory?
        @doms.uniq.size > 1 || @kinds.uniq.size > 1 || @names.uniq.size > 1
      end

      def filtered?
        @silos.any? || @globs.any? || @filters.any? || @names.any?
      end

      def dom
        @doms.first
      end

      def type
        @kinds.first
      end

      def named
        @names.first
      end

      def options
        { dom: dom, silos: silos, globs: globs, named: named }.compact
          .reject { |_, value| value.empty? }
      end

      private

      def start
        @doms, @kinds, @silos, @globs = Array.new(4) { [] }
        @filters, @names, @checks = Array.new(3) { [] }
      end

      def parse(words)
        @fork_word = words.first != 'dom'
        rest = words.dup
        take(rest.shift, rest) until rest.empty?
      end

      def take(word, rest)
        return take_dom(rest.shift) if word == 'dom'
        return take_silo(rest.shift) if word == 'silo'
        return take_named(word, rest.shift) if NAMED.include?(word)
        return take_fork(rest) if word == 'fork' && @fork_word

        take_word(word, rest)
      end

      def take_word(word, rest)
        return @filters << word if @known.include?(word)

        take_plural(word, rest)
      end

      def take_plural(word, rest)
        return take_forks(rest) if word == 'forks'

        kind = kind_of(word)
        return @usage = true unless kind || word == 'silos'

        @kinds << kind if kind
        @globs << rest.shift if rest.first&.include?('*')
      end

      def take_forks(rest)
        @forks = true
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

      def take_named(type, name)
        return @usage = true if name.nil? || VERBS.include?(name)

        @kinds << type
        @names << name
        @checks << [type, name]
      end

      def take_fork(rest)
        return @usage = true if rest.empty? || VERBS.include?(rest.first)

        @forks = true
        name = rest.slice!(0..).join(' ')
        @checks << ['fork', name]
        @silos << name
      end
    end
  end
end
