require_relative '../dom/store'
require_relative '../loops/agents'
require_relative '../loops/list'
require_relative '../nags/list'
require_relative '../silo/exact'
require_relative '../silo/list'
require_relative '../sentence'
require_relative '../silo/selector'
require_relative '../transcript/silo_registry'
require_relative 'sets'

module Dude
  module Helpers
    class Selection
      SOURCES = { 'nags' => Dude::Nags::List, 'loops' => Dude::Loops::List }
      FILTERS = SOURCES.keys
      MINUS = '[-FILTER]'

      SYNTAX = {
        'dom' => 'dom NAME [sort] [silo NAME] ' \
                 "[<type>s [GLOB]] [#{FILTERS.join('|')}] #{MINUS}",
        'silos' => 'silos [GLOB] [dom NAME] [silo NAME] ' \
                   "[<type>s [GLOB]] [#{FILTERS.join('|')}] #{MINUS}",
        'don' => 'don DOM [silo NAME] [<type>s [GLOB]] ' \
                 "[#{FILTERS.join('|')}] #{MINUS}",
        'nags' => 'nags [dom NAME] [silo NAME] [<type>s [GLOB]] ' \
                  "[#{(FILTERS - ['nags']).join('|')}] #{MINUS}",
        'loops' => 'loops [dom NAME] [silo NAME] [<type>s [GLOB]] ' \
                   "[#{(FILTERS - ['loops']).join('|')}] #{MINUS}"
      }

      def self.types_of(registry)
        registry.roster.values.filter_map { |data| data['type'] }.uniq
      end

      def self.syntax(command)
        SYNTAX.fetch(command) {
          "#{command} [GLOB] [dom NAME] [silo NAME] #{MINUS}"
        }
      end

      def self.default_sources
        SOURCES.transform_values(&:new)
      end

      def initialize(command, words, registry,
        sources = self.class.default_sources)
        @command = command
        @registry = registry
        @sets = Sets.new(sources, registry)
        @sentence = Dude::Sentence.new(words)
        @selector = Dude::Silo::Selector.new(@sentence.filters)
      end

      def call
        abort usage unless listable?
        check_names

        text = rows
        puts text unless text.empty? && @selector.dom
      end

      private

      def usage
        "Usage: dude #{self.class.syntax(@command)}"
      end

      def listable?
        @sentence.command == 'list' &&
          @sentence.filters.none? { |text| text.delete_prefix('-') == 'color' }
      end

      def selectors
        [@selector, *@selector.minus]
      end

      def check_names
        store = Dude::Dom::Store.new(@registry)
        names.each { |name| store.verify!(name) }
        pairs.each { |type, name| exact.verify!(type, name) }
        unknown = unknown_silo
        abort "unknown silo: #{unknown}" if unknown
      end

      def names = selectors.flat_map { |s| s.doms + s.dons }

      def pairs = selectors.flat_map(&:checks)

      def exact
        @exact ||= Dude::Silo::Exact.new(@registry.roster, known_silos)
      end

      def unknown_silo
        silos = selectors.flat_map(&:silos)
        return if silos.empty?

        (silos - known_silos).first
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
