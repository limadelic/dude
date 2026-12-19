module Dude
  module Silo
    class Selector
      VERBS = %w[on off wake sort]
      NAMED = %w[core idol solo]
      SCOPES = %w[dom don silo]

      attr_reader :silos, :globs, :doms, :dons, :filters, :checks, :minus,
        :unknown

      def initialize(words, types, known)
        @types = types
        @known = known
        @usage = @forks = false
        start
        parse(words)
      end

      def usage? = @usage

      def forks? = @forks

      def contradictory?
        @doms.uniq.size > 1 || @kinds.uniq.size > 1 || @names.uniq.size > 1
      end

      def filtered?
        [@silos, @globs, @filters, @names, @dons].any?(&:any?) || @minus.any?
      end

      def dom = @doms.first

      def type = @kinds.first

      def named = @names.first

      def options
        { dom: dom, silos: silos, globs: globs, named: named }.compact
          .reject { |_, value| value.empty? }
      end

      protected

      def take(word, rest)
        return take_minus(word, rest) if minus?(word)
        return take_scope(word, rest.shift) if SCOPES.include?(word)
        return take_named(word, rest.shift) if NAMED.include?(word)
        return take_fork(rest) if word == 'fork' && @fork_word

        take_word(word, rest)
      end

      private

      def start
        @doms, @kinds, @silos, @globs = Array.new(4) { [] }
        @filters, @names, @checks, @dons = Array.new(4) { [] }
        @minus = []
        @scopes = { 'dom' => @doms, 'don' => @dons, 'silo' => @silos }
      end

      def parse(words)
        @fork_word = words.first != 'dom'
        rest = words.dup
        take(rest.shift, rest) until rest.empty?
      end

      def minus?(word) = word.start_with?('-')

      def glob?(word) = word&.include?('*') && !minus?(word)

      def take_minus(word, rest)
        words = minus_words(word, rest)
        clause = self.class.new([], @types, @known)
        clause.take(words.shift, words)
        rest.replace(words)
        clause.usage? ? (@unknown ||= word) : (@minus << clause)
      end

      def minus_words(word, rest)
        name = word.delete_prefix('-')
        name.include?('*') ? ['silos', name, *rest] : [name, *rest]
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
        @globs << rest.shift if glob?(rest.first)
      end

      def take_forks(rest)
        @forks = true
        @globs << rest.shift if glob?(rest.first)
      end

      def kind_of(word) = @types.find { |known| "#{known}s" == word }

      def take_scope(word, name)
        return @usage = true if name.nil? || VERBS.include?(name)

        @scopes[word] << name
      end

      def take_named(type, name)
        return @usage = true if name.nil? || VERBS.include?(name)

        @kinds << type
        @names << name
        @checks << [type, name]
      end

      def take_fork(rest)
        words = rest.take_while { |word| !minus?(word) }
        return @usage = true if words.empty? || VERBS.include?(words.first)

        add_fork(rest.shift(words.size).join(' '))
      end

      def add_fork(name)
        @forks = true
        @checks << ['fork', name]
        @silos << name
      end
    end
  end
end
