require_relative '../../terminal'
require_relative '../../dudes/dom/store'
require_relative '../filters'
require_relative '../../claude/agents'
require_relative 'name_check'
require_relative '../../dudes/no_dude'
require_relative '../../dudes/lists/known'
require_relative '../nobody'
require_relative '../../dudes/lists/list'
require_relative '../../dudes/sleep/parked'
require_relative '../grammar/sentence'
require_relative 'selector'
require_relative '../../dudes/roster/reader'
require_relative 'sets'
require_relative 'options'

module Dude
  module Interface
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
          NameCheck.new(selectors, @registry, known).call

          text = rows
          return Terminal.puts text unless text.empty? && @selector.dom

          return unless @registry.all_doms.dig(@selector.dom, 'removed')

          Terminal.puts "unknown dom: #{@selector.dom}"
        end

        def blocks(struck: named_struck?)
          NameCheck.new(selectors, @registry, known).call
          return [] if @selector.contradictory?

          dude_list(struck)
            .blocks(@selector.type, forks: @selector.forks?, **options)
        end

        def all_names(every: false)
          return known.dudes if @sentence.every?

          check_hidden
          (listed(every) | (@selector.dudes & parked_names)) - hidden
        end

        def listed(every)
          blocks(struck: every || named_struck?).flat_map do |_header, pairs|
            pairs.map(&:first)
          end
        end

        def hidden = known.hidden

        def check_hidden
          gone = (@selector.dudes & hidden).first
          raise NoDude.named(gone, @registry) if gone
        end

        def dude_names(every: false)
          all_names(every: every).select { |name| known.dude?(name) }
        end

        def gone_named?
          dudes = @selector.dudes
          return false if @selector.dom || dudes.empty?

          return false if dudes.any? { |name| @registry.roster.key?(name) }

          (dudes - hidden - @registry.trashed).empty?
        end

        private

        def selectors
          [@selector, *@selector.minus]
        end

        def known = @known ||= Known.new(@registry)

        def parked_names = Parked.new.read.keys

        def rows
          text = @selector.contradictory? ? '' : listing
          return text unless text.empty?

          return Nobody.new(known).list_text if unfiltered?

          @selector.filtered? && !@selector.dom ? '0 dudes' : text
        end

        def unfiltered? = !@selector.filtered? && !@selector.dom

        def listing
          dude_list.call(@selector.type, forks: @selector.forks?, **options)
        end

        def named_struck? = @selector.forks? || @selector.dudes.any?

        def dude_list(struck = named_struck?)
          @renderer.new(
            Agents.new, Store.new, @registry,
            struck: struck
          )
        end

        def options = Options.new(@selector, @sets).call
      end
    end
  end
end
