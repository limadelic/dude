require 'thor'
require_relative 'selection'

module Dude
  module Helpers
    class TypeCommands
      def initialize(registry)
        @registry = registry
      end

      def define_on(thor)
        types = Dude::Helpers::Selection.types_of(@registry)
        types.each { |type| define_plural(thor, type) }
        (types | %w[fork]).each { |type| define_singular(thor, type) }
      end

      def self.exact_listing(type, name, registry)
        text = Dude::Silo::List.new(
          Dude::Loops::Agents.new, Dude::Dom::Store.new, registry
        ).call(type, silos: [name])
        abort "no #{type} named #{name}" if text.empty?

        text
      end

      private

      def define_plural(thor, type)
        name = "#{type}s"
        define_list(thor, name, type) unless thor.commands.key?(name)
      end

      def define_singular(thor, type)
        define_one(thor, type) unless thor.commands.key?(type)
      end

      def define_list(thor, name, type)
        registry = @registry
        thor.desc name, "List #{type}s by dom"
        thor.define_method(name) do |*words|
          Dude::Helpers::Selection.new(name, [name, *words], registry).call
        end
      end

      def define_one(thor, type)
        registry = @registry
        thor.desc type, "List the #{type} with this exact name"
        thor.define_method(type) do |*words|
          puts TypeCommands.exact_listing(type, words.join(' '), registry)
        end
      end
    end
  end
end
