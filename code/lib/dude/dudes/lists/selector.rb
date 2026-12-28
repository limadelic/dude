require_relative '../../filters'
require_relative '../../grammar/sentence'

module Dude
  module Dudes
    def self.selector(...) = Lists.selector(...)

    module Lists
      def self.selector(...) = Selector.new(...)

      class Selector
        NAMED = %w[idol solo]
        PLURALS = { 'idols' => 'idol', 'solos' => 'solo' }

        attr_reader :dudes, :globs, :fork_globs, :doms, :dons, :filters,
          :checks, :minus, :groups

        def initialize(terms, fork_set = false)
          @doms, @kinds, @dudes, @globs, @fork_globs = Array.new(5) { [] }
          @filters, @names, @checks, @dons = Array.new(4) { [] }
          @minus, @groups, @forks = [], [], false
          @fork_set = fork_set || terms.any? { |term| fork_word?(term) }
          terms.each { |term| take(term) }
        end

        def forks? = @forks

        def contradictory?
          @doms.uniq.size > 1 || @kinds.uniq.size > 1 || @names.uniq.size > 1
        end

        def filtered?
          [@dudes, @globs, @fork_globs, @filters, @names, @dons, @groups]
            .any?(&:any?) || @minus.any?
        end

        def dom = @doms.first

        def type = @kinds.first

        def named = @names.first

        def options
          {
            dom: dom, dudes: dudes, globs: globs, fork_globs: fork_globs,
            named: named, groups: groups
          }
            .compact
            .reject { |_, value| value.empty? }
        end

        private

        def take(term)
          return @minus << clause(term) if term.minus?

          take_kind(term.kind, term.name)
        end

        def clause(term) = self.class.new([term.plain], @fork_set)

        def fork_word?(term)
          !term.minus? && %w[forks fork].include?(term.kind)
        end

        def glob_list = @fork_set ? @fork_globs : @globs

        def take_kind(kind, name)
          return glob_list << kind if kind.include?('*')
          return scopes.fetch(kind) << name if scopes.key?(kind)
          return take_named(kind, name) if NAMED.include?(kind)
          return take_fork(name) if kind == 'fork'

          take_plain(kind)
        end

        def scopes
          { 'dom' => @doms, 'don' => @dons, Filters::NAMED => @dudes }
        end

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
          return @filters << kind if Filters::SETS.key?(kind)
          return @forks = true if kind == 'forks'

          @kinds << PLURALS[kind] if PLURALS.key?(kind)
        end
      end
    end
  end
end
