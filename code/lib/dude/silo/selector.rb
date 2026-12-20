module Dude
  module Silo
    class Selector
      NAMED = %w[core idol solo]
      LISTS = %w[nags loops]
      PLURALS = { 'cores' => 'core', 'idols' => 'idol', 'solos' => 'solo' }

      attr_reader :silos, :globs, :doms, :dons, :filters, :checks, :minus

      def initialize(texts)
        @doms, @kinds, @silos, @globs = Array.new(4) { [] }
        @filters, @names, @checks, @dons = Array.new(4) { [] }
        @minus = []
        @forks = false
        texts.each { |text| take(text) }
      end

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

      private

      def take(text)
        return @minus << clause(text) if text.start_with?('-')

        kind, name = text.split(' ', 2)
        take_kind(kind, name)
      end

      def clause(text) = self.class.new([text.delete_prefix('-')])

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
        @silos << name
      end

      def take_plain(kind)
        return @filters << kind if LISTS.include?(kind)
        return @forks = true if kind == 'forks'

        @kinds << PLURALS[kind] if PLURALS.key?(kind)
      end
    end
  end
end
