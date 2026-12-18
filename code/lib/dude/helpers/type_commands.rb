require 'thor'
require_relative '../silo/list'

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
        thor.desc name, "List #{type}s by dom"
        thor.define_method(name) { puts Dude::Silo::List.new.call(type) }
      end
    end
  end
end
