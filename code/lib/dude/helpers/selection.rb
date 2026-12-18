require_relative '../dom/store'
require_relative '../loops/agents'
require_relative '../loops/list'
require_relative '../nags/list'
require_relative '../silo/list'
require_relative '../silo/selector'
require_relative '../transcript/silo_registry'

module Dude
  module Helpers
    class Selection
      SOURCES = { 'nags' => Dude::Nags::List, 'loops' => Dude::Loops::List }
      FILTERS = SOURCES.keys

      SYNTAX = {
        'dom' => 'dom NAME [sort|fork ARG] [silo NAME] ' \
                 "[<type>s [GLOB]] [#{FILTERS.join('|')}]",
        'silos' => 'silos [GLOB] [dom NAME] [silo NAME] ' \
                   "[<type>s [GLOB]] [#{FILTERS.join('|')}]",
        'nags' => 'nags [dom NAME] [silo NAME] [<type>s [GLOB]] ' \
                  "[#{(FILTERS - ['nags']).join('|')}]",
        'loops' => 'loops [dom NAME] [silo NAME] [<type>s [GLOB]] ' \
                   "[#{(FILTERS - ['loops']).join('|')}]"
      }

      def self.types_of(registry)
        registry.roster.values.filter_map { |data| data['type'] }.uniq
      end

      def self.syntax(command)
        SYNTAX.fetch(command) { "#{command} [GLOB] [dom NAME] [silo NAME]" }
      end

      def self.default_sources
        SOURCES.transform_values(&:new)
      end

      def initialize(command, words, registry,
        sources = self.class.default_sources)
        @command = command
        @registry = registry
        @sources = sources
        types = self.class.types_of(registry)
        @selector = Dude::Silo::Selector.new(words, types, FILTERS)
      end

      def call
        abort usage if @selector.usage?
        check_names

        text = rows
        puts text unless text.empty? && @selector.dom
      end

      def exact(missing)
        abort usage if @selector.usage?

        text = listing
        abort missing if text.empty?

        puts text
      end

      private

      def usage
        "Usage: dude #{self.class.syntax(@command)}"
      end

      def check_names
        unknown = unknown_dom
        abort "unknown dom: #{unknown}" if unknown
        unknown = unknown_silo
        abort "unknown silo: #{unknown}" if unknown
      end

      def unknown_dom
        return if @selector.doms.empty?

        (@selector.doms - known_doms).first
      end

      def known_doms
        names = Dude::Dom::Store.new.load.map { |dom| dom['name'] }
        names | @registry.doms.keys
      end

      def unknown_silo
        return if @selector.silos.empty?

        (@selector.silos - known_silos).first
      end

      def known_silos
        names = Dude::Loops::Agents.new.rows('--all').map { |row| row['name'] }
        names | @registry.roster.keys
      end

      def rows
        text = @selector.contradictory? ? '' : listing
        text.empty? && @selector.filtered? && !@selector.dom ? '0 silos' : text
      end

      def listing
        store = Dude::Dom::Store.new
        Dude::Silo::List.new(Dude::Loops::Agents.new, store, @registry)
          .call(@selector.type, **options)
      end

      def options
        return @selector.options if @selector.filters.empty?

        @selector.options.merge(sets: sets)
      end

      def sets
        @selector.filters.map { |word| @sources.fetch(word).rows.map(&:first) }
      end
    end
  end
end
