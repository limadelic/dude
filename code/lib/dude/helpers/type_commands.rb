require 'thor'
require_relative 'selection'

module Dude
  module Helpers
    class TypeCommands
      def initialize(types)
        @types = types
      end

      def define_on(thor)
        @types.each do |type|
          name = "#{type}s"
          next if thor.commands.key?(name)

          define_list(thor, name, type)
        end
      end

      private

      def define_list(thor, name, type)
        types = @types
        thor.desc name, "List #{type}s by dom"
        thor.define_method(name) do |*words|
          Dude::Helpers::Selection.new([name, *words], types).call
        end
      end
    end
  end
end
