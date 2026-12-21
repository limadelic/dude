require_relative '../dom/store'
require_relative '../filters'
require_relative '../loops/agents'
require_relative '../silo/exact'
require_relative '../silo/list'
require_relative '../silo/parked'
require_relative '../sentence'
require_relative '../silo/selector'
require_relative '../transcript/silo_registry'
require_relative 'sets'

module Dude
  module Helpers
    class Selection
      def initialize(words, registry, sources = Filters.sources, renderer: Dude::Silo::List)
        @registry = registry
        @renderer = renderer
        @sets = Sets.new(sources, registry)
        @sentence = Dude::Sentence.new(words)
        @selector = Dude::Silo::Selector.new(@sentence.terms)
      end

      def call
        check_names

        text = rows
        puts text unless text.empty? && @selector.dom
      end

      def blocks(struck: named_struck?)
        check_names
        return [] if @selector.contradictory?

        silo_list(struck)
          .blocks(@selector.type, forks: @selector.forks?, **options)
      end

      def all_names(every: false)
        struck = every || named_struck?
        names = blocks(struck: struck).flat_map do |_header, pairs|
          pairs.map(&:first)
        end
        names | ((@selector.silos & parked_names) - @registry.removed)
      end

      def silo_names(every: false)
        all_names(every: every).select { |name| @registry.roster.key?(name) }
      end

      private

      def selectors
        [@selector, *@selector.minus]
      end

      def check_names
        store = Dude::Dom::Store.new(@registry)
        names.each { |name| store.verify!(name) }
        pairs.each { |type, name| exact.verify!(type, name) }
        unknown = unknown_silo
        Dude::Silo::Exact.abort_missing('silo', unknown) if unknown
      end

      def names = selectors.flat_map { |s| s.doms + s.dons }

      def pairs = selectors.flat_map(&:checks)

      def exact
        @exact ||= Dude::Silo::Exact.new(@registry.known_rows, known_silos)
      end

      def unknown_silo
        silos = selectors.flat_map(&:silos)
        return if silos.empty?

        (silos - known_silos).first
      end

      def known_silos
        @known_silos ||= live_names | @registry.known | parked_names
      end

      def live_names
        rows = Dude::Loops::Agents.new.rows('--all')
        rows.map { |row| row['name'] } - @registry.removed
      end

      def parked_names
        Dude::Silo::Parked.new.read.keys
      end

      def rows
        text = @selector.contradictory? ? '' : listing
        text.empty? && @selector.filtered? && !@selector.dom ? '0 silos' : text
      end

      def listing
        silo_list.call(@selector.type, forks: @selector.forks?, **options)
      end

      def named_struck? = @selector.forks? || @selector.silos.any?

      def silo_list(struck = named_struck?)
        store = Dude::Dom::Store.new
        @renderer.new(
          Dude::Loops::Agents.new, store, @registry,
          struck: struck
        )
      end

      def options
        extra = {}
        extra[:sets] = @sets.call(@selector) if filtering?
        extra[:minus] = @sets.minus(@selector) if @selector.minus.any?
        @selector.options.merge(extra)
      end

      def filtering?
        @selector.filters.any? || @selector.dons.any?
      end
    end
  end
end
