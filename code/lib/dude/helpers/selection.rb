require_relative '../dom/don_name'
require_relative '../dom/store'
require_relative '../loops/agents'
require_relative '../loops/list'
require_relative '../nags/list'
require_relative '../silo/exact'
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
        'don' => 'don DOM [silo NAME] [<type>s [GLOB]] ' \
                 "[#{FILTERS.join('|')}]",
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

      private

      def usage
        "Usage: dude #{self.class.syntax(@command)}"
      end

      def check_names
        store = Dude::Dom::Store.new(@registry)
        (@selector.doms + @selector.dons).each { |name| store.verify!(name) }
        @selector.checks.each { |type, name| exact.verify!(type, name) }
        unknown = unknown_silo
        abort "unknown silo: #{unknown}" if unknown
      end

      def exact
        @exact ||= Dude::Silo::Exact.new(@registry.roster, known_silos)
      end

      def unknown_silo
        return if @selector.silos.empty?

        (@selector.silos - known_silos).first
      end

      def known_silos
        @known_silos ||= begin
          names = Dude::Loops::Agents.new.rows('--all').map { |row| row['name'] }
          names | @registry.roster.keys
        end
      end

      def rows
        text = @selector.contradictory? ? '' : listing
        text.empty? && @selector.filtered? && !@selector.dom ? '0 silos' : text
      end

      def listing
        store = Dude::Dom::Store.new
        Dude::Silo::List.new(
          Dude::Loops::Agents.new, store, @registry,
          struck: struck?
        )
          .call(@selector.type, forks: @selector.forks?, **options)
      end

      def struck?
        @selector.forks? && %w[forks dom].include?(@command)
      end

      def options
        return @selector.options unless filtering?

        @selector.options.merge(sets: sets)
      end

      def filtering?
        @selector.filters.any? || @selector.dons.any?
      end

      def sets
        @selector.filters.map { |word| source_names(word) } + don_sets
      end

      def source_names(word)
        @sources.fetch(word).rows.map(&:first)
      end

      def don_sets
        @selector.dons.map { |dom| [don_of(dom)] }
      end

      def don_of(dom)
        Dude::Dom::DonName.new(dom, @registry).call
      end
    end
  end
end
