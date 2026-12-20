require_relative '../dom/store'
require_relative '../loops/agents'
require_relative '../loops/list'
require_relative '../nags/list'
require_relative '../silo/colored'
require_relative '../silo/exact'
require_relative '../silo/list'
require_relative '../sentence'
require_relative '../silo/selector'
require_relative '../transcript/silo_registry'
require_relative 'sets'

module Dude
  module Helpers
    class Selection
      SOURCES = {
        'nags' => Dude::Nags::List, 'loops' => Dude::Loops::List,
        'color' => Dude::Silo::Colored
      }

      def self.default_sources
        SOURCES.transform_values(&:new)
      end

      def initialize(words, registry, sources = self.class.default_sources)
        @registry = registry
        @sets = Sets.new(sources, registry)
        @sentence = Dude::Sentence.new(words)
        @selector = Dude::Silo::Selector.new(@sentence.terms)
      end

      def call
        check_names

        text = rows
        puts text unless text.empty? && @selector.dom
      end

      def blocks(struck: @selector.forks?)
        check_names
        return [] if @selector.contradictory?

        list(struck).blocks(@selector.type, forks: @selector.forks?, **options)
      end

      def all_names(every: false)
        struck = every || @selector.forks? || @selector.silos.any?
        blocks(struck: struck).flat_map { |_header, pairs| pairs.map(&:first) }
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
        @known_silos ||= live_names | @registry.known
      end

      def live_names
        rows = Dude::Loops::Agents.new.rows('--all')
        rows.map { |row| row['name'] } - @registry.removed
      end

      def rows
        text = @selector.contradictory? ? '' : listing
        text.empty? && @selector.filtered? && !@selector.dom ? '0 silos' : text
      end

      def listing
        list.call(@selector.type, forks: @selector.forks?, **options)
      end

      def list(struck = @selector.forks?)
        store = Dude::Dom::Store.new
        Dude::Silo::List.new(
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
