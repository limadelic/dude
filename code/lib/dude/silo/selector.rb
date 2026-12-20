module Dude
  module Silo
    class Selector
      NAMED = %w[core idol solo]
      SETS = %w[nags loops color]
      PLURALS = { 'cores' => 'core', 'idols' => 'idol', 'solos' => 'solo' }

      attr_reader :silos, :globs, :doms, :dons, :filters, :checks, :minus,
        :groups

      def initialize(terms)
        @doms, @kinds, @silos, @globs = Array.new(4) { [] }
        @filters, @names, @checks, @dons = Array.new(4) { [] }
        @minus, @groups = [], []
        @forks = false
        terms.each { |term| take(term) }
      end

      def forks? = @forks

      def contradictory?
        @doms.uniq.size > 1 || @kinds.uniq.size > 1 || @names.uniq.size > 1
      end

      def filtered?
        [@silos, @globs, @filters, @names, @dons, @groups].any?(&:any?) ||
          @minus.any?
      end

      def dom = @doms.first

      def type = @kinds.first

      def named = @names.first

      def options
        { dom: dom, silos: silos, globs: globs, named: named, groups: groups }
          .compact
          .reject { |_, value| value.empty? }
      end

      private

      def take(term)
        return @minus << clause(term) if term.minus?

        take_kind(term.kind, term.name)
      end

      def clause(term) = self.class.new([term.plain])

      def take_kind(kind, name)
        return @globs << kind if kind.include?('*')
        return scopes.fetch(kind) << name if scopes.key?(kind)
        return take_named(kind, name) if NAMED.include?(kind)
        return take_fork(name) if kind == 'fork'

        take_plain(kind)
      end

      def scopes = { 'dom' => @doms, 'don' => @dons, 'silo' => @silos }

      def take_named(kind, name)
        @kinds << kind
        @names << name
        @checks << [kind, name]
      end

      def take_fork(name)
        @forks = true
        @checks << ['fork', name]
        @groups << name
      end

      def take_plain(kind)
        return @filters << kind if SETS.include?(kind)
        return @forks = true if kind == 'forks'

        @kinds << PLURALS[kind] if PLURALS.key?(kind)
      end
    end
  end
end
