require 'thor'
require_relative '../dom/store'
require_relative '../silo/list'
require_relative 'selection'

module Dude
  module Helpers
    class DonCommand < Thor
      default_task :list

      desc "list DOM [FILTERS]", "Show the don of a dom"
      def list(dom = nil, *words)
        return chain(dom, words) if words.any?

        abort "Usage: dude don DOM" unless dom

        Dude::Dom::Store.new(Dude::Helpers.registry).verify!(dom)
        puts Dude::Silo::List.new.dons(dom)
      end

      private

      def chain(dom, words)
        Selection.new('don', ['don', dom, *words], Dude::Helpers.registry).call
      end
    end
  end
end
