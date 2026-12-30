require_relative '../../terminal'
require_relative '../../dudes/dom/store'
require_relative '../../filters'
require_relative '../../claude/agents'
require_relative '../../dudes/lists/exact'
require_relative '../../dudes/no_dude'
require_relative '../../dudes/lists/known'
require_relative '../../dudes/nobody'
require_relative '../../dudes/lists/list'
require_relative '../../dudes/sleep/parked'
require_relative '../../grammar/sentence'
require_relative '../../dudes/lists/selector'
require_relative '../../dudes/roster/reader'
require_relative 'sets'

module Dude
  module Helpers
    module Target
      class Selection
        include Grammar
        include Dudes
        include Dudes::Lists
        NAMED = Filters::NAMED
        Agents = Claude::Agents
        Parked = Dudes::Sleep::Parked
        Store = Dudes::Dom::Store

        def initialize(words, registry, sources = Filters.sources,
          renderer: List)
          @registry = registry
          @renderer = renderer
          @sets = Sets.new(sources, registry)
          @sentence = Sentence.new(words)
          @selector = Selector.new(@sentence.terms)
        end

        def call
          check_names

          text = rows
          Terminal.puts text unless text.empty? && @selector.dom
        end

        def blocks(struck: named_struck?)
          check_names
          return [] if @selector.contradictory?

          dude_list(struck)
            .blocks(@selector.type, forks: @selector.forks?, **options)
        end

        def all_names(every: false)
          return Known.new(@registry).dudes if @sentence.every?

          check_hidden
          (listed(every) | (@selector.dudes & parked_names)) - hidden
        end

        def listed(every)
          blocks(struck: every || named_struck?).flat_map do |_header, pairs|
            pairs.map(&:first)
          end
        end

        def hidden = Known.new(@registry).hidden

        def check_hidden
          gone = (@selector.dudes & hidden).first
          raise NoDude.named(gone, @registry) if gone
        end

        def dude_names(every: false)
          all_names(every: every).select { |name| @registry.roster.key?(name) }
        end

        def gone_named?
          dudes = @selector.dudes
          !@selector.dom && dudes.any? && (dudes - hidden).empty?
        end

        private

        def selectors
          [@selector, *@selector.minus]
        end

        def check_names
          store = Store.new(@registry)
          names.each { |name| store.verify!(name) }
          pairs.each { |type, name| exact.verify!(type, name) }
          check_known
        end

        def check_known
          unknown = unknown_dude
          Exact.refuse(NAMED, unknown) if unknown
        end

        def names = selectors.flat_map { |s| s.doms + s.dons }

        def pairs = selectors.flat_map(&:checks)

        def exact = @exact ||= Exact.new(@registry.known_rows, known_dudes)

        def unknown_dude
          dudes = selectors.flat_map(&:dudes)
          return if dudes.empty?

          (dudes - known_dudes).first
        end

        def known_dudes = @known_dudes ||= Known.new(@registry).names

        def parked_names = Parked.new.read.keys

        def rows
          text = @selector.contradictory? ? '' : listing
          return text unless text.empty?
          return nobody.text if unfiltered? && nobody.none?

          @selector.filtered? && !@selector.dom ? '0 dudes' : text
        end

        def unfiltered? = !@selector.filtered? && !@selector.dom

        def nobody = Nobody.new(Known.new(@registry))

        def listing
          dude_list.call(@selector.type, forks: @selector.forks?, **options)
        end

        def named_struck? = @selector.forks? || @selector.dudes.any?

        def dude_list(struck = named_struck?)
          store = Store.new
          @renderer.new(
            Agents.new, store, @registry,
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
end
