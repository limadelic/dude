require_relative '../silo/list'
require_relative '../silo/selector'
require_relative '../transcript/silo_registry'

module Dude
  module Helpers
    class Selection
      USAGE = 'Usage: dude dom NAME [sort|fork ARG|<type>s]'

      def self.registry_types
        registry = Dude::Transcript::SiloRegistry.new
        registry.load
        registry.roster.values.filter_map { |data| data['type'] }.uniq
      end

      def initialize(words, types = self.class.registry_types)
        @selector = Dude::Silo::Selector.new(words, types)
      end

      def call
        abort USAGE if @selector.usage?

        text = rows
        puts text unless text.empty? && @selector.dom
      end

      private

      def rows
        text = @selector.empty? ? '' : listing
        text.empty? && @selector.names.any? ? '0 silos' : text
      end

      def listing
        Dude::Silo::List.new.call(@selector.type, **@selector.options)
      end
    end
  end
end
