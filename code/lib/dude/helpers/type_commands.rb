require 'thor'
require_relative 'selection'
require_relative '../silo/exact'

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
          listing_of(lister, type, name)
        end
      end

      def listing_of(lister, type, name)
        return named_listing(lister, type, name) if type == 'idol'

        lister.call(type, silos: [name])
      end

      def named_listing(lister, type, name)
        Dude::Silo::Exact.new(@registry.roster).verify!(type, name)
        lister.call(type, named: name)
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
          singular_listing(type, words, &select)
        end
      end

      def singular_listing(type, words, &select)
        if type != 'fork' && words.include?('forks')
          typed_forks(type, words - ['forks'])
        else
          exact_listing(type, words.join(' '), &select)
        end
      end

      def typed_forks(type, words)
        Dude::Helpers::Selection.new(
          'forks', ['forks', type, *words], @registry
        ).call
      end

      def exact_listing(type, name)
        abort "Usage: dude #{type} NAME" if name.empty?

        lister = Dude::Silo::List.new(
          Dude::Loops::Agents.new, Dude::Dom::Store.new, @registry
        )
        text = yield(lister, name)
        Dude::Silo::Exact.abort_missing(type, name) if text.empty?

        puts text
      end

      def define(thor, name, description, &run)
        thor.desc name, description
        thor.define_method(name) { |*words| run.call(words) }
      end
    end
  end
end
