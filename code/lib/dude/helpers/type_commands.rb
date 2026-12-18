require 'thor'
require_relative 'selection'

module Dude
  module Helpers
    class TypeCommands
      def initialize(registry)
        @registry = registry
      end

      def define_on(thor)
        Dude::Helpers::Selection.types_of(@registry).each do |type|
          name = "#{type}s"
          next if thor.commands.key?(name)

          define_list(thor, name, type)
        end
      end

      private

      def define_list(thor, name, type)
        registry = @registry
        thor.desc name, "List #{type}s by dom"
        thor.define_method(name) do |*words|
          Dude::Helpers::Selection.new(name, [name, *words], registry).call
        end
      end
    end
  end
end
