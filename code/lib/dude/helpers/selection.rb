require_relative '../dom/store'
require_relative '../loops/agents'
require_relative '../silo/list'
require_relative '../silo/selector'
require_relative '../transcript/silo_registry'

module Dude
  module Helpers
    class Selection
      SYNTAX = {
        'dom' => 'dom NAME [sort|fork ARG] [silo NAME] [<type>s [GLOB]]',
        'silos' => 'silos [GLOB] [dom NAME] [silo NAME] [<type>s [GLOB]]'
      }

      def self.types_of(registry)
        registry.roster.values.filter_map { |data| data['type'] }.uniq
      end

      def self.syntax(command)
        SYNTAX.fetch(command) { "#{command} [GLOB] [dom NAME] [silo NAME]" }
      end

      def initialize(command, words, registry)
        @command = command
        @registry = registry
        types = self.class.types_of(registry)
        @selector = Dude::Silo::Selector.new(words, types)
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
          .call(@selector.type, **@selector.options)
      end
    end
  end
end
