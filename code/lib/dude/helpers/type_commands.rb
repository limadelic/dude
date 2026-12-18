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
        types.each { |type| define_type(thor, type) }
        define_fork(thor)
      end

      private

      def define_type(thor, type)
        define_plural(thor, type)
        define_singular(thor, type) do |lister, name|
          lister.call(type, silos: [name])
        end
      end

      def define_fork(thor)
        define_plural(thor, 'fork')
        define_singular(thor, 'fork') do |lister, name|
          lister.call(forks: true, silos: [name])
        end
      end

      def define_plural(thor, type)
        name = "#{type}s"
        return if thor.commands.key?(name)

        define(thor, name, "List #{type}s by dom") do |words|
          Dude::Helpers::Selection.new(name, [name, *words], @registry).call
        end
      end

      def define_singular(thor, type, &select)
        return if thor.commands.key?(type)

        define(thor, type, "List the #{type} with this exact name") do |words|
          exact_listing(type, words.join(' '), &select)
        end
      end

      def exact_listing(type, name)
        abort "Usage: dude #{type} NAME" if name.empty?

        lister = Dude::Silo::List.new(
          Dude::Loops::Agents.new, Dude::Dom::Store.new, @registry
        )
        text = yield(lister, name)
        abort "no #{type} named #{name}" if text.empty?

        puts text
      end

      def define(thor, name, description, &run)
        thor.desc name, description
        thor.define_method(name) { |*words| run.call(words) }
      end
    end
  end
end
