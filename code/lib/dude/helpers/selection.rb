require_relative '../dom/store'
require_relative '../loops/agents'
require_relative '../silo/list'
require_relative '../silo/selector'
require_relative '../transcript/silo_registry'

module Dude
  module Helpers
    class Selection
      SYNTAX = {
        'dom' => 'dom NAME [sort|fork ARG] [<type>s] [NAME ...]',
        'silos' => 'silos [dom NAME] [<type>s] [NAME ...]'
      }

      def self.types_of(registry)
        registry.roster.values.filter_map { |data| data['type'] }.uniq
      end

      def self.syntax(command)
        SYNTAX.fetch(command) { "#{command} [dom NAME] [NAME ...]" }
      end

      def initialize(command, words, registry)
        @command = command
        @registry = registry
        types = self.class.types_of(registry)
        @selector = Dude::Silo::Selector.new(words, types)
      end

      def call
        abort usage if @selector.usage?
        unknown = unknown_dom
        abort "unknown dom: #{unknown}" if unknown

        text = rows
        puts text unless text.empty? && @selector.dom
      end

      private

      def usage
        "Usage: dude #{self.class.syntax(@command)}"
      end

      def unknown_dom
        return if @selector.doms.empty?

        (@selector.doms - known_doms).first
      end

      def known_doms
        names = Dude::Dom::Store.new.load.map { |dom| dom['name'] }
        names | @registry.doms.keys
      end

      def rows
        text = @selector.contradictory? ? '' : listing
        text.empty? && @selector.names.any? ? '0 silos' : text
      end

      def listing
        store = Dude::Dom::Store.new
        Dude::Silo::List.new(Dude::Loops::Agents.new, store, @registry)
          .call(@selector.type, **@selector.options)
      end
    end
  end
end
